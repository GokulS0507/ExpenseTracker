import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class ThemeSelectionScreen extends StatelessWidget {
  const ThemeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final currentTheme = settings.currentThemeName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Theme'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 0.95, // Made taller for better internal alignment
        ),
        itemCount: AppTheme.themes.length,
        itemBuilder: (context, index) {
          final themeName = AppTheme.themes.keys.elementAt(index);
          final themeSet = AppTheme.themes[themeName]!;
          final themeData = themeSet.light;
          final isSelected = currentTheme == themeName;

          return GestureDetector(
            onTap: () => settings.setTheme(themeName),
            child: Container(
              decoration: BoxDecoration(
                color: themeData.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? themeData.primaryColor : Colors.grey.withOpacity(0.2),
                  width: isSelected ? 3 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    // Layout Preview
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Fake AppBar
                        Container(
                          height: 32,
                          color: themeData.appBarTheme.backgroundColor,
                          alignment: Alignment.center,
                          child: Container(
                            width: 60,
                            height: 6,
                            decoration: BoxDecoration(
                              color: themeData.appBarTheme.foregroundColor?.withOpacity(0.5) ?? Colors.grey,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        // Fake Content
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: themeData.colorScheme.secondary,
                                      child: const Icon(Icons.person, size: 16, color: Colors.white),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 80,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: themeData.colorScheme.primary.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: themeData.cardTheme.color,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const Spacer(),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: themeData.primaryColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text('Action', style: TextStyle(fontSize: 10, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isSelected)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: themeData.primaryColor,
                          child: const Icon(Icons.check, size: 16, color: Colors.white),
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        color: Colors.black.withOpacity(0.6),
                        child: Text(
                          themeName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
