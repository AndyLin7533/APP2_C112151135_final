import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import 'category_order_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isEditMode = false;

  Future<void> _confirmAndDelete(
      ThemeProvider themeProvider, Color color) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除顏色'),
        content: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('確定要刪除此顏色嗎？')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('刪除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      themeProvider.removeColor(color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        _buildHeader(context, primary),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _sectionTitle('類別'),
              const SizedBox(height: 12),
              _card(
                context,
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CategoryOrderScreen()),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.sort_rounded,
                            color: primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('類別排序',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
                            SizedBox(height: 2),
                            Text('調整收入、支出類別的顯示順序',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          color: Colors.grey.shade400),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle('外觀'),
              const SizedBox(height: 12),
              _card(
                context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 標題列 + 編輯按鈕
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('主題色彩',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _isEditMode = !_isEditMode),
                          child: Text(
                            _isEditMode ? '完成' : '編輯',
                            style: TextStyle(
                                fontSize: 13,
                                color: primary,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        // 所有可用色票（使用中排第一，其餘依使用紀錄）
                        ...() {
                          final activeARGB =
                              themeProvider.primaryColor.toARGB32();
                          final list =
                              themeProvider.availableColors.toList();
                          // 安全保護：使用中顏色一定排第一
                          final activeIdx = list.indexWhere(
                              (c) => c.toARGB32() == activeARGB);
                          if (activeIdx < 0) {
                            list.insert(0, themeProvider.primaryColor);
                          } else if (activeIdx > 0) {
                            final c = list.removeAt(activeIdx);
                            list.insert(0, c);
                          }
                          return list.map((color) {
                            final isActive =
                                color.toARGB32() == activeARGB;
                            return _ColorSwatch(
                              color: color,
                              isSelected: isActive,
                              onTap: _isEditMode
                                  ? (isActive
                                      ? null
                                      : () => _confirmAndDelete(
                                          themeProvider, color))
                                  : () =>
                                      themeProvider.setPrimaryColor(color),
                            );
                          });
                        }(),
                        // 新增按鈕（編輯模式才顯示）
                        if (_isEditMode)
                          _AddColorButton(
                            enabled: themeProvider.canAddColor,
                            onTap: themeProvider.canAddColor
                                ? () async {
                                    final result =
                                        await showDialog<Color>(
                                      context: context,
                                      builder: (_) => _ColorPickerDialog(
                                        initialColor:
                                            themeProvider.primaryColor,
                                      ),
                                    );
                                    if (result != null) {
                                      themeProvider.addColor(result);
                                    }
                                  }
                                : null,
                          ),
                      ],
                    ),
                    // 編輯模式說明 / 上限提示
                    if (_isEditMode)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          themeProvider.canAddColor
                              ? '點擊顏色可刪除，使用中的顏色無法刪除'
                              : '已達上限（最多 20 個），點擊顏色可刪除',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _card(
                context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('字體大小',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    _FontSizeSlider(
                      index: themeProvider.fontSizeIndex,
                      primary: primary,
                      onChanged: themeProvider.setFontSizeIndex,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _card(
                context,
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('深色模式',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          SizedBox(height: 2),
                          Text('切換深色 / 淺色主題',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: themeProvider.setDarkMode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle('其他資訊'),
              const SizedBox(height: 12),
              _card(
                context,
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.info_outline_rounded,
                          color: primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('APP 版本',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    Text('v1.0.0',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade500)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Text(
        '設定',
        style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey));
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── 色票圓鈕 ─────────────────────────────────────────────────────────────────

class _ColorSwatch extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _ColorSwatch({
    required this.color,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected
              ? Border.all(color: Colors.black54, width: 3)
              : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : null,
      ),
    );
  }
}

// ── 字體大小三節點拉桿 ────────────────────────────────────────────────────────

class _FontSizeSlider extends StatelessWidget {
  final int index;
  final Color primary;
  final ValueChanged<int> onChanged;

  static const _labels = ['小', '中', '大'];
  // 節點圓圈直徑（視覺上由小到大）
  static const _sizes = [18.0, 26.0, 36.0];

  const _FontSizeSlider({
    required this.index,
    required this.primary,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 軌道：寬度為 2/3，剛好從左圓心連到右圓心
              FractionallySizedBox(
                widthFactor: 2 / 3,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // 三個節點：各佔 1/3 等寬，圓圈置中
              Row(
                children: List.generate(3, (i) {
                  final isSelected = i == index;
                  final size = _sizes[i];
                  return Expanded(
                    child: Center(
                      child: GestureDetector(
                        onTap: () => onChanged(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                isSelected ? primary : Colors.grey.shade400,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color:
                                          primary.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // 標籤列：與節點相同的 Expanded 結構，確保完全對齊
        Row(
          children: List.generate(3, (i) {
            final isSelected = i == index;
            return Expanded(
              child: Center(
                child: Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? primary : Colors.grey.shade500,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ── 新增顏色按鈕 ─────────────────────────────────────────────────────────────

class _AddColorButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onTap;

  const _AddColorButton({required this.enabled, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled
              ? const SweepGradient(
                  colors: [
                    Color(0xFFFF0000),
                    Color(0xFFFFFF00),
                    Color(0xFF00FF00),
                    Color(0xFF00FFFF),
                    Color(0xFF0000FF),
                    Color(0xFFFF00FF),
                    Color(0xFFFF0000),
                  ],
                )
              : null,
          color: enabled ? null : Colors.grey.shade300,
        ),
        child: Icon(
          enabled ? Icons.add : Icons.lock_outline,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

// ── 色彩選擇器對話框 ──────────────────────────────────────────────────────────

class _ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  const _ColorPickerDialog({required this.initialColor});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
  }

  Color get _color => _hsv.toColor();

  @override
  Widget build(BuildContext context) {
    final hueColor = HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor();

    return AlertDialog(
      title: const Text('自訂主題色彩'),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 20),
            _sliderLabel('色相'),
            _gradientSlider(
              value: _hsv.hue / 360,
              gradient: const LinearGradient(colors: [
                Color(0xFFFF0000),
                Color(0xFFFFFF00),
                Color(0xFF00FF00),
                Color(0xFF00FFFF),
                Color(0xFF0000FF),
                Color(0xFFFF00FF),
                Color(0xFFFF0000),
              ]),
              onChanged: (v) =>
                  setState(() => _hsv = _hsv.withHue(v * 360)),
            ),
            const SizedBox(height: 12),
            _sliderLabel('飽和度'),
            _gradientSlider(
              value: _hsv.saturation,
              gradient: LinearGradient(colors: [Colors.white, hueColor]),
              onChanged: (v) =>
                  setState(() => _hsv = _hsv.withSaturation(v)),
            ),
            const SizedBox(height: 12),
            _sliderLabel('亮度'),
            _gradientSlider(
              value: _hsv.value,
              gradient: LinearGradient(colors: [Colors.black, hueColor]),
              onChanged: (v) => setState(() => _hsv = _hsv.withValue(v)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _color),
          child: const Text('確認'),
        ),
      ],
    );
  }

  Widget _sliderLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      );

  Widget _gradientSlider({
    required double value,
    required LinearGradient gradient,
    required ValueChanged<double> onChanged,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: gradient,
          ),
        ),
        SliderTheme(
          data: const SliderThemeData(
            trackHeight: 0,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
            thumbColor: Colors.white,
            overlayColor: Colors.white24,
            activeTrackColor: Colors.transparent,
            inactiveTrackColor: Colors.transparent,
          ),
          child: Slider(
            value: value.clamp(0.0, 1.0),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
