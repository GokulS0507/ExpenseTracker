import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../constants/app_constants.dart';
import '../services/export_service.dart';
import '../providers/expense_provider.dart';
import 'theme_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback? onBack;
  const SettingsScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.currentTheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else if (onBack != null) {
              onBack!();
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0, bottom: 120.0),
        child: Column(
          children: [
            _buildSection(
              context,
              'Preferences',
              [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.currency_exchange,
                  title: 'Currency',
                  subtitle: '${settings.currencyCode} (${settings.currencySymbol})',
                  onTap: () => _showCurrencyPicker(context, settings),
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.color_lens_outlined,
                  title: 'Theme Settings',
                  subtitle: settings.currentThemeName,
                  trailing: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ThemeSelectionScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              'Notifications',
              [
                SwitchListTile(
                  title: const Text('Daily Reminder', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(settings.isDailyReminderEnabled 
                      ? 'Alert at ${settings.dailyReminderTime.format(context)}' 
                      : 'Disabled'),
                  value: settings.isDailyReminderEnabled,
                  activeColor: Theme.of(context).primaryColor,
                  onChanged: (val) async {
                     if (val) {
                       final time = await showTimePicker(
                         context: context,
                         initialTime: settings.dailyReminderTime,
                       );
                       if (time != null) {
                         settings.setDailyReminder(true, time: time);
                       }
                     } else {
                       settings.setDailyReminder(false);
                     }
                  },
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.notifications_active, color: Theme.of(context).primaryColor, size: 20),
                  ),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.warning_amber_rounded, color: Theme.of(context).primaryColor, size: 20),
                  ),
                  title: const Text('Monthly Expense Limit', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(settings.expenseLimit > 0 
                      ? '${settings.currencySymbol}${settings.expenseLimit.toStringAsFixed(0)}' 
                      : 'Not set'),
                  trailing: const Icon(Icons.edit, size: 18),
                  onTap: () {
                    _showExpenseLimitDialog(context, settings);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              'About',
              [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.description_outlined,
                  title: 'Privacy Policy',
                  onTap: () => _showPrivacyPolicy(context),
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.info_outline,
                  title: 'Version',
                  subtitle: '1.0.0',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('SmartSpend'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.account_balance_wallet, size: 48, color: Theme.of(context).primaryColor),
                            const SizedBox(height: 16),
                            const Text('Version 1.0.0'),
                            const Text('Build 100'),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              'Data',
              [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.picture_as_pdf, // Or description
                  title: 'Export as PDF',
                  onTap: () async {
                    final provider = context.read<ExpenseProvider>();
                    if (provider.transactions.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No data to export')));
                      return;
                    }
                    await ExportService().exportToPDF(
                      provider.transactions, 
                      settings.currencySymbol,
                      settings.currencyCode,
                    );
                  },
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.table_chart,
                  title: 'Export as CSV',
                  onTap: () async {
                    final provider = context.read<ExpenseProvider>();
                    if (provider.transactions.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No data to export')));
                      return;
                    }
                    await ExportService().exportToCSV(provider.transactions);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark 
                  ? Colors.white60 
                  : Colors.grey.shade600,
            ),
          ),
        ),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }

  void _showCurrencyPicker(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Currency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: AppConstants.currencies.length,
                  itemBuilder: (context, index) {
                    final c = AppConstants.currencies[index];
                    final isSelected = settings.currencyCode == c['code'];
                    return ListTile(
                      title: Text('${c['name']} (${c['code']})'),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Color(0xFF8B5CF6))
                          : Text(c['symbol']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () {
                        settings.setCurrency(c['symbol']!, c['code']!);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'Your financial data is stored locally and stays on your device. We use AdMob for non-intrusive ads.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showExpenseLimitDialog(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(text: settings.expenseLimit > 0 ? settings.expenseLimit.toStringAsFixed(0) : '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Monthly Limit'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'e.g. 5000',
            prefixText: settings.currencySymbol,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 0.0;
              settings.setExpenseLimit(val);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? Colors.white10 
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: Text('Ad', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
