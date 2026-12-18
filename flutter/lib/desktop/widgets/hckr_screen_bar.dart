// HCKR Remote: fixed screen bar above the remote view, and the focus sidebar.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/hckr_layout.dart';
import '../../common/shared_state.dart';
import '../../common/widgets/toolbar.dart';
import '../../consts.dart';
import '../../models/model.dart';
import '../../models/platform_model.dart';
import '../../models/state_model.dart';

const double kHckrScreenBarHeight = 44.0;

const Color _bg = Color(0xFF1C1410);
const Color _chipBg = Color(0xFF2A1D15);
const Color _accent = Color(0xFFD9C29A);
const Color _onAccent = Color(0xFF1C1410);
const Color _text = Color(0xFFEDE6DA);
const Color _muted = Color(0xFFBDB2A2);

class HckrScreenBar extends StatelessWidget {
  final String id;
  final FFI ffi;

  const HckrScreenBar({Key? key, required this.id, required this.ffi})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ffi.ffiModel,
      builder: (context, _) => Obx(() => _build()),
    );
  }

  Widget _build() {
    if (stateGlobal.fullscreen.isTrue) {
      return const SizedBox.shrink();
    }
    final left = <Widget>[];
    final right = <Widget>[];
    final c = ffi.canvasModel;
    final layout = c.hckrLayout.value;
    final focus = c.hckrFocusDisplay.value;
    if (ffi.ffiModel.pi.isSet.isTrue) {
      final pi = ffi.ffiModel.pi;
      final cur = CurrentDisplayState.find(id).value;
      final multi = hckrMultiDisplay(ffi);
      final inFocus = multi && cur == kAllDisplayValue && layout != 'linje';
      left.add(const Padding(
        padding: EdgeInsets.only(right: 8),
        child: Text('Skærme', style: TextStyle(color: _muted, fontSize: 12)),
      ));
      final virtualIdx = _virtualIndexMap(pi);
      for (var i = 0; i < pi.displays.length; i++) {
        final d = pi.displays[i];
        final active = inFocus ? focus == i : cur == i;
        final vIndex = virtualIdx[i];
        left.add(_HckrDisplayChip(
          active: active,
          tooltip: 'Skærm ${i + 1} · ${d.width}×${d.height}'
              '${vIndex != null ? ' · virtuel' : ''}',
          shape: _monitorShape(d, active),
          label: '${i + 1}',
          onTap: () => hckrSetLayout(
              ffi, layout == 'linje' || !multi ? 'fokus' : layout,
              display: i),
          onClose: vIndex == null
              ? null
              : () => bind.sessionToggleVirtualDisplay(
                  sessionId: ffi.sessionId, index: vIndex, on: false),
        ));
      }
      if (showVirtualDisplayMenu(ffi)) {
        left.add(const SizedBox(width: 4));
        left.add(_iconChip(Icons.add, 'Ny virtuel skærm',
            _canAddVirtual(pi) ? _addVirtual : null));
      }
      if (multi) {
        right.add(_layoutButton('linje', 'Linje', Icons.view_column_outlined,
            cur == kAllDisplayValue && layout == 'linje'));
        right.add(_layoutButton('fokus', 'Fokus', Icons.vertical_split_outlined,
            cur == kAllDisplayValue && layout == 'fokus'));
      }
    }
    right.add(_layoutButton('fuld', 'Fuld', Icons.fullscreen, false));
    return Container(
      height: kHckrScreenBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: Color(0x2ED9C29A))),
      ),
      child: Row(children: [
        ...left,
        const Spacer(),
        ...right,
      ]),
    );
  }

  // Maps display index -> index for sessionToggleVirtualDisplay.
  Map<int, int> _virtualIndexMap(PeerInfo pi) {
    final res = <int, int>{};
    if (!showVirtualDisplayMenu(ffi)) return res;
    final virtualDisplays = <int>[];
    for (var i = 0; i < pi.displays.length; i++) {
      if (pi.displays[i].isVirtualDisplayResolution) virtualDisplays.add(i);
    }
    if (pi.isRustDeskIdd) {
      final used = List<int>.from(pi.RustDeskVirtualDisplays)..sort();
      for (var k = 0; k < virtualDisplays.length && k < used.length; k++) {
        res[virtualDisplays[k]] = used[k];
      }
    } else if (pi.isAmyuniIdd) {
      for (final i in virtualDisplays) {
        res[i] = 0;
      }
    }
    return res;
  }

  bool _canAddVirtual(PeerInfo pi) => pi.isRustDeskIdd
      ? pi.RustDeskVirtualDisplays.length < kMaxVirtualDisplayCount
      : pi.amyuniVirtualDisplayCount < kMaxVirtualDisplayCount;

  void _addVirtual() {
    final pi = ffi.ffiModel.pi;
    var index = 0;
    if (pi.isRustDeskIdd) {
      final used = pi.RustDeskVirtualDisplays;
      index = -1;
      for (var i = 1; i <= kMaxVirtualDisplayCount; i++) {
        if (!used.contains(i)) {
          index = i;
          break;
        }
      }
      if (index < 0) return;
    }
    bind.sessionToggleVirtualDisplay(
        sessionId: ffi.sessionId, index: index, on: true);
  }

  Widget _layoutButton(String layout, String label, IconData icon, bool active) {
    return _chip(
      active: active,
      tooltip: label,
      onTap: () => hckrSetLayout(ffi, layout),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: active ? _onAccent : _text),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(color: active ? _onAccent : _text, fontSize: 13)),
      ]),
    );
  }

  Widget _iconChip(IconData icon, String tooltip, VoidCallback? onTap) {
    return _chip(
      active: false,
      tooltip: tooltip,
      onTap: onTap,
      child: Icon(icon, size: 16, color: onTap == null ? _muted : _text),
    );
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
    required VoidCallback? onTap,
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

class _HckrDisplayChip extends StatefulWidget {
  final bool active;
  final String tooltip;
  final Widget shape;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClose;

  const _HckrDisplayChip({
    required this.active,
    required this.tooltip,
    required this.shape,
    required this.label,
    required this.onTap,
    this.onClose,
  });

  @override
  State<_HckrDisplayChip> createState() => _HckrDisplayChipState();
}

class _HckrDisplayChipState extends State<_HckrDisplayChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.active ? _onAccent : _text;
    final showClose = _hover && widget.onClose != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Tooltip(
        message: widget.tooltip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Material(
            color: widget.active ? _accent : _chipBg,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              canRequestFocus: false,
              onTap: widget.onTap,
              child: Container(
                height: 32,
                padding: const EdgeInsets.only(left: 10, right: 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  widget.shape,
                  const SizedBox(width: 8),
                  Text(widget.label,
                      style: TextStyle(
                          color: fg,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  SizedBox(
                    width: 20,
                    child: showClose
                        ? InkWell(
                            canRequestFocus: false,
                            borderRadius: BorderRadius.circular(10),
                            onTap: widget.onClose,
                            child: Icon(Icons.close, size: 14, color: fg),
                          )
                        : null,
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HckrLayoutOverlay extends StatelessWidget {
  final FFI ffi;

  const HckrLayoutOverlay({Key? key, required this.ffi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ffi.canvasModel,
      builder: (context, _) => Obx(() => _build()),
    );
  }

  Widget _build() {
    final c = ffi.canvasModel;
    final layout = c.hckrLayout.value;
    final sideW = c.hckrSidebarW.value;
    c.hckrWeights.length;
    if (!c.hckrLayoutActive) return const SizedBox.shrink();
    final children = <Widget>[];
    if (layout == 'fokus') {
      children.add(Positioned(
          top: 0, bottom: 0, right: 0, width: sideW, child: _sidebar()));
      children.add(Positioned(
        top: 0,
        bottom: 0,
        right: sideW - 4,
        width: 8,
        child: _handle((dx) {
          final maxW = c.size.width * 0.6;
          c.hckrSidebarW.value = min(max(sideW - dx, 160.0), maxW);
          c.hckrRefreshLayout();
        }),
      ));
    } else if (layout == 'linje') {
      final displays = ffi.ffiModel.pi.displays;
      final dividers = c.hckrLineDividers();
      for (var i = 0; i < dividers.length; i++) {
        children.add(Positioned(
          top: 0,
          bottom: 0,
          left: dividers[i] - 4,
          width: 8,
          child: _handle((dx) {
            final weights = c.hckrLineWeights(displays);
            final total = weights.fold<double>(0, (a, b) => a + b);
            final avail = c.hckrLineAvail(displays.length);
            if (avail <= 0) return;
            final delta = dx * total / avail;
            final minW = total * 0.1;
            if (weights[i] + delta < minW || weights[i + 1] - delta < minW) {
              return;
            }
            weights[i] += delta;
            weights[i + 1] -= delta;
            c.hckrWeights.assignAll(weights);
            c.hckrRefreshLayout();
          }),
        ));
      }
    }
    return Stack(children: children);
  }

  Widget _handle(void Function(double dx) onDrag) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
        child: Center(
          child: Container(width: 2, color: const Color(0x55D9C29A)),
        ),
      ),
    );
  }

  Widget _sidebar() {
    final c = ffi.canvasModel;
    final displays = ffi.ffiModel.pi.displays;
    final focus = c.hckrFocusIndex(displays.length);
    final items = <Widget>[
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
        child: Text('ANDRE SKÆRME',
            style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 1.6)),
      ),
    ];
    for (var i = 0; i < displays.length; i++) {
      if (i == focus) continue;
      final d = displays[i];
      final textureId = ffi.textureModel.getTextureId(i);
      items.add(Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            canRequestFocus: false,
            onTap: () => hckrSetLayout(ffi, 'fokus', display: i),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x24EDE6DA), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AspectRatio(
                      aspectRatio: d.height > 0 ? d.width / d.height : 16 / 9,
                      child: Container(
                        color: Colors.black,
                        child: Obx(() => Texture(
                              textureId: textureId.value,
                              filterQuality: FilterQuality.low,
                            )),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
                    child: Text('Skærm ${i + 1} · ${d.width}×${d.height}',
                        style: const TextStyle(color: _text, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ));
    }
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: _bg,
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
    );
  }
}
