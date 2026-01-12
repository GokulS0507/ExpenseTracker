import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/pin_service.dart';
import '../services/auth_service.dart';
import 'dart:async';

class PinLockOverlay extends StatefulWidget {
  final Widget child;
  final bool isInitiallyLocked;
  final String uid;

  const PinLockOverlay({
    super.key,
    required this.child,
    required this.uid,
    this.isInitiallyLocked = true,
  });

  static PinLockOverlayState? of(BuildContext context) {
    return context.findAncestorStateOfType<PinLockOverlayState>();
  }

  @override
  State<PinLockOverlay> createState() => PinLockOverlayState();
}

class PinLockOverlayState extends State<PinLockOverlay> with WidgetsBindingObserver {
  final PinService _pinService = PinService();
  bool _isLocked = true;
  bool _isSettingUp = false;
  bool _isConfirming = false;
  
  String _pin = '';
  String _firstPin = ''; 
  String _statusText = 'Enter PIN';
  bool _showError = false;
  Timer? _lockoutTimer;

  bool get isLocked => _isLocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPinStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockoutTimer?.cancel();
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
     if (state == AppLifecycleState.paused) {
         lock();
     }
  }

  void lock() {
    if (mounted && AuthService().currentUser != null) {
      setState(() {
        _isLocked = true;
        _pin = '';
        _showError = false;
        _statusText = 'Enter PIN';
      });
    }
  }

  Future<void> _checkPinStatus() async {
    final hasPin = await _pinService.isPinSet(widget.uid);
    if (mounted) {
      if (!hasPin) {
        setState(() {
          _isLocked = true;
          _isSettingUp = true;
          _statusText = 'Create Secure PIN';
        });
      } else {
        setState(() {
          _isLocked = widget.isInitiallyLocked;
          _isSettingUp = false;
          _statusText = 'Enter Your PIN';
        });
      }
    }
  }

  void _onDigitPress(String digit) async {
    if (_pinService.isLockedOut) {
       _startLockoutTimer();
       return;
    }

    if (_pin.length < 4) {
      setState(() {
        if (_pin.length == 0) HapticFeedback.lightImpact();
        _pin += digit;
        _showError = false;
      });
    }

    if (_pin.length == 4) {
      if (_isSettingUp) {
        if (_isConfirming) {
            if (_pin == _firstPin) {
                await _pinService.setPin(widget.uid, _pin);
                setState(() {
                    _isLocked = false;
                    _isSettingUp = false;
                    _isConfirming = false;
                    _pin = '';
                });
                HapticFeedback.mediumImpact();
            } else {
                setState(() {
                    _statusText = 'PINs mismatch. Try again.';
                    _pin = '';
                    _firstPin = '';
                    _isConfirming = false;
                    _showError = true;
                });
                HapticFeedback.vibrate();
            }
        } else {
            setState(() {
                _firstPin = _pin;
                _pin = '';
                _isConfirming = true;
                _statusText = 'Confirm Your PIN';
            });
            HapticFeedback.mediumImpact();
        }
      } else {
        final isValid = await _pinService.verifyPin(widget.uid, _pin);
        if (isValid) {
          setState(() {
            _isLocked = false;
            _pin = '';
          });
          HapticFeedback.mediumImpact();
        } else {
          setState(() {
            _pin = '';
            _showError = true;
            if (_pinService.isLockedOut) {
               _startLockoutTimer();
            } else {
               _statusText = 'Incorrect PIN';
            }
          });
          HapticFeedback.vibrate();
        }
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
      HapticFeedback.selectionClick();
    }
  }

  void _startLockoutTimer() {
      setState(() => _statusText = 'Too many attempts. Wait');
      _lockoutTimer?.cancel();
      _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!_pinService.isLockedOut) {
              timer.cancel();
              if (mounted) setState(() => _statusText = 'Enter Your PIN');
          } else {
              final remaining = _pinService.lockoutRemaining.inSeconds;
              if (mounted) setState(() => _statusText = 'Retry in ${remaining}s');
          }
      });
  }

  void _forgotPin() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset PIN?'),
        content: const Text('Forgot your PIN? You will need to log in again using your email and password to reset it.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _pinService.removePin(widget.uid);
              AuthService().signOut();
            }, 
            child: const Text('Logout & Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = const Color(0xFF8B5CF6); // App primary purple

    return Stack(
      children: [
        widget.child,
        if (_isLocked)
          Positioned.fill(
            child: Material(
              color: theme.scaffoldBackgroundColor,
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.shield_outlined, size: 40, color: primaryColor),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _statusText,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _showError ? Colors.red : theme.colorScheme.onBackground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSettingUp ? 'Set a 4-digit PIN to protect your data' : 'Please verify your identity',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 48),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final filled = index < _pin.length;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled ? primaryColor : Colors.transparent,
                            border: Border.all(
                              color: filled ? primaryColor : Colors.grey.withOpacity(0.5),
                              width: 2,
                            ),
                            boxShadow: filled ? [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ] : [],
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                    _buildNumpad(context, primaryColor),
                    const SizedBox(height: 24),
                    if (!_isSettingUp)
                      TextButton(
                        onPressed: _forgotPin,
                        child: Text(
                          'Forgot PIN?',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNumpad(BuildContext context, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['1', '2', '3'].map((d) => _buildDigitBtn(d, primaryColor)).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['4', '5', '6'].map((d) => _buildDigitBtn(d, primaryColor)).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['7', '8', '9'].map((d) => _buildDigitBtn(d, primaryColor)).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 70),
              _buildDigitBtn('0', primaryColor),
              _buildDeleteBtn(primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDigitBtn(String digit, Color primaryColor) {
    return InkWell(
      onTap: () => _onDigitPress(digit),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.white.withOpacity(0.05) 
              : Colors.grey.withOpacity(0.05),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteBtn(Color primaryColor) {
    return InkWell(
      onTap: _onDelete,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 70,
        height: 70,
        child: const Icon(Icons.backspace_outlined, size: 24),
      ),
    );
  }
}
