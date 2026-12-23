import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

class ThemeModeColors extends StatefulWidget {
  const ThemeModeColors({
    super.key,
    required this.flexSchemeColor,
    this.backgroundColor,
    this.label,
    this.semanticLabel,
    this.labelStyle,
    this.labelAbove = true,
    this.selectedBorder,
    this.unselectedBorder,
    this.elevation = 0,
    this.optionButtonPadding,
    this.optionButtonMargin,
    this.optionButtonBorderRadius = 5,
    this.height = 24,
    this.width = 24,
    this.borderRadius = 4,
    this.padding,
    this.hoverColor,
    this.focusColor,
    this.setFocusOnTap,
  }) : assert(elevation >= 0.0, 'Elevation must be >= 0.0');

  final FlexSchemeColor flexSchemeColor;

  final Color? backgroundColor;

  final String? label;

  final String? semanticLabel;

  final TextStyle? labelStyle;

  final bool labelAbove;

  final BorderSide? selectedBorder;

  final BorderSide? unselectedBorder;

  final double elevation;

  final EdgeInsetsGeometry? optionButtonPadding;

  final EdgeInsetsGeometry? optionButtonMargin;

  final double optionButtonBorderRadius;

  final double height;

  final double width;

  final double borderRadius;

  final EdgeInsetsGeometry? padding;

  final Color? hoverColor;

  final Color? focusColor;

  final bool? setFocusOnTap;

  @override
  State<ThemeModeColors> createState() => _ThemeModeColorsState();
}

class _ThemeModeColorsState extends State<ThemeModeColors> {
  late final FocusNode _focusNode;

  double padX = 0;
  double padY = 0;

  static const EdgeInsets _padding = EdgeInsets.all(3);

  static const EdgeInsets _optionButtonMargin = EdgeInsets.all(4);

  void updatePaddings() {
    final EdgeInsetsGeometry padding = widget.padding ?? _padding;
    if (padding is EdgeInsets) {
      padX = (padding.left + padding.right) * 2;
      padY = (padding.top + padding.bottom) * 2;
    } else if (padding is EdgeInsetsDirectional) {
      padX = (padding.start + padding.end) * 2;
      padY = (padding.top + padding.bottom) * 2;
    }
    final EdgeInsetsGeometry optionButtonMargin =
        widget.optionButtonMargin ?? _optionButtonMargin;
    if (optionButtonMargin is EdgeInsets) {
      padX += optionButtonMargin.left + optionButtonMargin.right;
      padY += optionButtonMargin.top + optionButtonMargin.bottom;
    } else if (optionButtonMargin is EdgeInsetsDirectional) {
      padX += optionButtonMargin.start + optionButtonMargin.end;
      padY += optionButtonMargin.top + optionButtonMargin.bottom;
    }
  }

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    updatePaddings();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ThemeModeColors oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.padding != oldWidget.padding ||
        widget.optionButtonMargin != oldWidget.optionButtonMargin) {
      updatePaddings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color effectiveHoverColor = widget.hoverColor ??
        (theme.brightness == Brightness.light
            ? const Color(0x50BCBCBC)
            : const Color(0x99555555));

    return Semantics(
      label: widget.semanticLabel ?? widget.label ?? 'Theme mode option button',
      button: true,
      enabled: true,
      child: Padding(
        padding: widget.optionButtonPadding ??
            const EdgeInsetsDirectional.only(start: 6),
        child: Row(
          children: <Widget>[
            Column(
              children: <Widget>[
                if (widget.label != null && widget.labelAbove)
                  Text(
                    widget.label!,
                    style: widget.labelStyle ?? theme.textTheme.bodySmall,
                    semanticsLabel: '',
                  ),
                Material(
                  elevation: widget.elevation,
                  color: widget.backgroundColor,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(widget.optionButtonBorderRadius),
                    ),
                    side: widget.unselectedBorder ??
                        BorderSide(
                          color: theme.dividerColor,
                        ),
                  ),
                  child: Stack(
                    children: <Widget>[
                      Padding(
                        padding:
                            widget.optionButtonMargin ?? _optionButtonMargin,
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                _SchemeColorBox(
                                  color: widget.flexSchemeColor.primary,
                                  height: widget.height,
                                  width: widget.width,
                                  borderRadius: widget.borderRadius,
                                  padding: widget.padding ?? _padding,
                                ),
                                _SchemeColorBox(
                                  color: widget.flexSchemeColor.secondary,
                                  height: widget.height,
                                  width: widget.width,
                                  borderRadius: widget.borderRadius,
                                  padding: widget.padding ?? _padding,
                                ),
                              ],
                            ),
                            Row(
                              children: <Widget>[
                                _SchemeColorBox(
                                  color:
                                      widget.flexSchemeColor.primaryContainer,
                                  height: widget.height,
                                  width: widget.width,
                                  borderRadius: widget.borderRadius,
                                  padding: widget.padding ?? _padding,
                                ),
                                _SchemeColorBox(
                                  color: widget.flexSchemeColor.tertiary,
                                  height: widget.height,
                                  width: widget.width,
                                  borderRadius: widget.borderRadius,
                                  padding: widget.padding ?? _padding,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: SizedBox(
                          width: widget.width * 2 + padX,
                          height: widget.height * 2 + padY,
                        ),
                      )
                    ],
                  ),
                ),
                if (widget.label != null && !widget.labelAbove)
                  Text(
                    widget.label!,
                    style: widget.labelStyle ?? theme.textTheme.bodySmall,
                    semanticsLabel: '',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SchemeColorBox extends StatelessWidget {
  /// Default constructor.
  const _SchemeColorBox({
    required this.color,
    this.height = 24,
    this.width = 24,
    this.borderRadius = 4,
    this.padding = const EdgeInsets.all(3),
  });

  /// The background color used to draw an individual scheme color box.
  ///
  /// Required, cannot be null.
  final Color color;

  /// The height of an individual scheme color box.
  ///
  /// Defaults to 24 dp.
  final double height;

  /// The width of an individual scheme color box.
  ///
  /// Defaults to 24 dp.
  final double width;

  /// The circular borderRadius of an individual scheme color box.
  ///
  /// Defaults to 4 dp.
  final double borderRadius;

  /// Padding around an individual scheme color box.
  ///
  /// Defaults to `const EdgeInsets.all(3)`.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
        ),
      ),
    );
  }
}
