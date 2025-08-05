import 'package:flutter/material.dart';
import 'package:grandparents_dialer/models/settings.dart';
import 'package:grandparents_dialer/services/service_locator.dart';
import 'package:grandparents_dialer/widgets/translated_text.dart';

class SettingsModal extends StatefulWidget {
  const SettingsModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const SettingsModal(),
    );
  }

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  late Settings _currentSettings;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentSettings = settingsService.currentSettings;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          if (_isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildCompactGridCountSection(),
                  const SizedBox(height: 16),
                  _buildCompactTextSizeSection(),
                  const SizedBox(height: 16),
                  _buildCompactLanguageSection(),
                  const SizedBox(height: 16),
                  _buildCompactThemeModeSection(),
                  const SizedBox(height: 24),
                  _buildQuickActions(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          const Icon(Icons.settings,size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TranslatedText(
              'quick_settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
               
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactGridCountSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).toInt())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.grid_view, size: 20),
              const SizedBox(width: 8),
              AnimatedBuilder(
                animation: translationService,
                builder: (context, child) {
                  return Text(
                    '${'grid_layout'.tr}: ${_currentSettings.gridCount} ${'grid_layout_columns'.tr}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(5, (index) {
              final count = index + 1;
              final isSelected = _currentSettings.gridCount == count;
              
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 4 ? 8 : 0),
                  child: GestureDetector(
                    onTap: () => _updateGridCount(count),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.deepOrange : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.deepOrange : Colors.grey,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          count.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.grey[800],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTextSizeSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).toInt())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.text_fields, size: 20),
              const SizedBox(width: 8),
              AnimatedBuilder(
                animation: translationService,
                builder: (context, child) {
                  return Text(
                    '${'text_size'.tr}: ${_currentSettings.textSize.round()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('A', style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: _currentSettings.textSize,
                  min: 12,
                  max: 40,
                  divisions: 14,
                  activeColor: Colors.deepOrange,
                  onChanged: _updateTextSize,
                ),
              ),
              const Text('A', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLanguageSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).toInt())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language,  size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedBuilder(
                  animation: translationService,
                  builder: (context, child) {
                    return Text(
                      '${'language'.tr}: ${settingsService.currentLanguageDisplayName}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: DropdownButtonFormField<String>(
              value: _currentSettings.language,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                isDense: true,
              ),
              items: settingsService.supportedLanguages.map((language) {
                return DropdownMenuItem<String>(
                  value: language.code,
                  child: Text(language.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  _updateLanguage(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactThemeModeSection() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha((0.2 * 255).toInt())),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette, size: 20),
              const SizedBox(width: 8),
              TranslatedText(
                'theme_mode',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildCompactThemeButton('system', Icons.brightness_auto, 'auto'),
              const SizedBox(width: 8),
              _buildCompactThemeButton('light', Icons.brightness_7, 'light'),
              const SizedBox(width: 8),
              _buildCompactThemeButton('dark', Icons.brightness_3, 'dark'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactThemeButton(String value, IconData icon, String label) {
    final bool isSelected = _currentSettings.themeModeString == value;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => _updateThemeMode(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepOrange : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.deepOrange : Colors.grey,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey[600],
                size: 20,
              ),
              const SizedBox(height: 4),
              AnimatedBuilder(
                animation: translationService,
                builder: (context, child) {
                  return Text(
                    label.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _resetSettings,
            icon: const Icon(Icons.refresh, size: 18),
            label: TranslatedText('reset'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red[600],
              side: BorderSide(color: Colors.red[600]!),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.check, size: 18),
            label: TranslatedText('done'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  // Update methods (same as SettingsScreen but optimized for modal)
  void _updateGridCount(int count) async {
    setState(() {
      _currentSettings = _currentSettings.copyWith(gridCount: count);
    });
    
    try {
      await settingsService.updateGridCount(count);
    } catch (e) {
      _showErrorSnackBar('settings_update_failed'.tr);
    }
  }

  void _updateTextSize(double size) async {
    setState(() {
      _currentSettings = _currentSettings.copyWith(textSize: size);
    });
    
    try {
      await settingsService.updateTextSize(size);
    } catch (e) {
      _showErrorSnackBar('settings_update_failed'.tr);
    }
  }

  void _updateLanguage(String language) async {
    setState(() {
      _currentSettings = _currentSettings.copyWith(language: language);
    });
    
    try {
      await settingsService.updateLanguage(language);
    } catch (e) {
      _showErrorSnackBar('settings_update_failed'.tr);
    }
  }

  void _updateThemeMode(String themeMode) async {
    setState(() {
      _currentSettings = _currentSettings.copyWith(themeModeString: themeMode);
    });
    
    try {
      await settingsService.updateThemeMode(themeMode);
    } catch (e) {
      _showErrorSnackBar('settings_update_failed'.tr);
    }
  }

  void _resetSettings() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: TranslatedText('reset_settings'),
        content: TranslatedText('reset_settings_confirm'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: TranslatedText('cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
            ),
            child: TranslatedText('reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        await settingsService.resetToDefaults();
        setState(() {
          _currentSettings = settingsService.currentSettings;
          _isLoading = false;
        });
        _showSuccessSnackBar('settings_reset_success'.tr);
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('settings_update_failed'.tr);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green[600],
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
