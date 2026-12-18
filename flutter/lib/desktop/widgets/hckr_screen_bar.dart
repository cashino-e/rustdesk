// HCKR Remote: fixed screen bar shown above the remote view.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common.dart';
import '../../common/shared_state.dart';
import '../../consts.dart';
import '../../models/model.dart';
import '../../models/state_model.dart';

const double kHckrScreenBarHeight = 44.0;

class HckrScreenBar extends StatelessWidget {
  final String id;
  final FFI ffi;

  const HckrScreenBar({Key? key, required this.id, required this.ffi})
      : super(key: key);

  static const Color _bg = Color(0xFF1C1410);
  static const Color _chipBg = Color(0xFF2A1D15);
  static const Color _accent = Color(0xFFD9C29A);
  static const Color _onAccent = Color(0xFF1C1410);
  static const Color _text = Color(0xFFEDE6DA);
  static const Color _muted = Color(0xFFBDB2A2);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (stateGlobal.fullscreen.isTrue) {
        return const SizedBox.shrink();
      }
      final children = <Widget>[];
      if (ffi.ffiModel.pi.isSet.isTrue) {
        final pi = ffi.ffiModel.pi;
        final cur = CurrentDisplayState.find(id).value;
        children.add(const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Text('Skærme',
              style: TextStyle(color: _muted, fontSize: 12)),
        ));
        for (var i = 0; i < pi.displays.length; i++) {
          final d = pi.displays[i];
          final active = cur == i;
          children.add(_chip(
            active: active,
            tooltip: 'Skærm ${i + 1} · ${d.width}×${d.height}',
            onTap: () {
              if (CurrentDisplayState.find(id).value != i) {
                openMonitorInTheSameTab(i, ffi, pi, updateCursorPos: false);
              }
            },
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _monitorShape(d, active),
              const SizedBox(width: 8),
              Text('${i + 1}',
                  style: TextStyle(
                      color: active ? _onAccent : _text,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ]),
          ));
        }
        if (pi.isSupportMultiDisplay && pi.displays.length > 1) {
          final active = cur == kAllDisplayValue;
          children.add(const SizedBox(width: 6));
          children.add(_chip(
            active: active,
            tooltip: 'Alle skærme på én linje',
            onTap: () {
              if (CurrentDisplayState.find(id).value != kAllDisplayValue) {
                openMonitorInTheSameTab(kAllDisplayValue, ffi, pi,
                    updateCursorPos: false);
              }
            },
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.view_column_outlined,
                  size: 16, color: active ? _onAccent : _text),
              const SizedBox(width: 6),
              Text('Linje',
                  style: TextStyle(
                      color: active ? _onAccent : _text, fontSize: 13)),
            ]),
          ));
        }
      }
      return Container(
        height: kHckrScreenBarHeight,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: const BoxDecoration(
          color: _bg,
          border: Border(bottom: BorderSide(color: Color(0x2ED9C29A))),
        ),
        child: Row(children: [
          ...children,
          const Spacer(),
          const Text('Mus tilbage: linje · Mus frem: skærm',
              style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(width: 10),
          _chip(
            active: false,
            tooltip: 'Fuldskærm',
            onTap: () => stateGlobal.setFullscreen(true),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.fullscreen, size: 18, color: _text),
              SizedBox(width: 6),
              Text('Fuld', style: TextStyle(color: _text, fontSize: 13)),
            ]),
          ),
        ]),
      );
    });
  }

  Widget _monitorShape(Display d, bool active) {
    const h = 14.0;
    double w = d.height > 0 ? h * d.width / d.height : h * 16 / 9;
    if (w < 10) w = 10;
    if (w > 32) w = 32;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: active ? _onAccent : _accent, width: 1.4),
      ),
    );
  }

  Widget _chip({
    required bool active,
    required VoidCallback onTap,
    required Widget child,
    String? tooltip,
  }) {
    final chip = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: active ? _accent : _chipBg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          canRequestFocus: false,
          onTap: onTap,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }
}
