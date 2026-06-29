import 'package:flutter/material.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';

class CustomNavBar extends StatefulWidget {
  const CustomNavBar({super.key});

  @override
  State<CustomNavBar> createState() => _CustomNavBarState();
}

class _CustomNavBarState extends State<CustomNavBar> {
  int _selected = 0;

  static const _icons = [
    Icons.home_outlined,
    Icons.bookmark_outline,
    Icons.favorite_outline,
    Icons.person_outline,
  ];
  static const _activeIcons = [
    Icons.home,
    Icons.bookmark,
    Icons.favorite,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: const BoxDecoration(
        color: appInputBg,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_icons.length, (i) {
            final isSelected = _selected == i;
            return GestureDetector(
              onTap: () => setState(() => _selected = i),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 72,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isSelected ? _activeIcons[i] : _icons[i],
                        key: ValueKey(isSelected),
                        color: isSelected ? appPrimary : appTextDim,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}