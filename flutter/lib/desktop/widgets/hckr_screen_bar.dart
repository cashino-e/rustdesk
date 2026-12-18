// HCKR Remote: fixed screen bar above the remote view, and the focus sidebar.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../common.dart';
import '../../common/hckr_layout.dart';
import '../../common/shared_state.dart';
import '../../common/widgets/dialog.dart';
import '../../common/widgets/toolbar.dart';
import '../../consts.dart';
import '../../models/model.dart';
import '../../models/platform_model.dart';
import '../../models/state_model.dart';
import 'remote_toolbar.dart';

const double kHckrScreenBarHeight = 60.0;

const Color _bg = Color(0xFF1C1410);
const Color _chipBg = Color(0xFF2A1D15);
const Color _accent = Color(0xFFD9C29A);
const Color _onAccent = Color(0xFF1C1410);
const Color _text = Color(0xFFEDE6DA);
const Color _muted = Color(0xFFBDB2A2);
const Color _danger = Color(0xFF8E3F2B);

const String _hckrMarkSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 553 560">'
    '<path fill="#D9C29A" d="M77 2.9c-38.2 8.3 -66.8 37.8 -75.1 77.6 c -2 9.6 -1.6 29.4 1 39.8 c 4.5 18.8 14.1 35.8 27.4 48.4 c 9.3 8.8 14.5 12.4 26 17.8 c 11 5.2 18.3 7.2 33.2 9 c 6.4 0.8 14.1 2.5 18 4 c 18.1 6.8 34.2 20.9 43.8 38.5 c 7.6 13.9 10.7 26.1 10.7 42.6 c 0 24.5 -9 45.6 -26.8 62.6 c -13.8 13.2 -27.7 19.8 -45.6 21.8 c -14 1.6 -23.7 4.3 -35.1 9.9 c -27.2 13.4 -46 38.3 -52.6 69.6 c -2.1 9.6 -1.6 29.4 1 39.9 c 9.8 40.7 42.3 69.7 83.5 74.6 c 17 2 34 -0.9 50.3 -8.5 c 11.3 -5.3 16.9 -9.1 25.2 -16.9 c 20.7 -19.8 31.1 -45 31.1 -75.7 c 0 -18.1 3 -40.7 8 -60.9 c 22.4 -89.8 88.7 -160.9 176.2 -188.8 c 23.7 -7.6 43 -10.9 72.3 -12.2 c 21.3 -1 28.8 -2.2 40 -6.4 c 28.5 -10.8 50 -34.5 59.2 -65.1 c 2.4 -8.2 2.7 -10.5 2.7 -26 c 0 -20.2 -1.5 -27.2 -9.3 -43 c -13.9 -28.1 -37.3 -46.3 -67.6 -52.6 c -29.2 -6.1 -60.7 2.8 -83 23.3 c -9.5 8.8 -16.4 18.3 -22 30.1 c -5.4 11.3 -8 20.9 -9.5 34.9 c -1.8 16.2 -6.1 26.9 -16.4 40.4 c -18.7 24.5 -51.1 37.3 -81.5 32 c -17.2 -3 -31.6 -10.3 -44.4 -22.6 c -15.2 -14.4 -22.5 -29.1 -25.1 -50.1 c -2.6 -20.5 -6.5 -31.7 -16.2 -46.7 c -12.7 -19.4 -33.3 -34.3 -55.9 -40.3 c -11.5 -3.1 -32 -3.5 -43.5 -1Zm34.2 50.1c20.3 6.2 34.4 27.7 32.4 49.2 c -2.3 25.1 -22.4 43.8 -47.1 43.8 c -17.9 0 -34.1 -10.2 -42 -26.4 c -10.5 -21.3 -4.4 -46.1 14.6 -60.1 c 12.1 -8.9 26.9 -11.2 42.1 -6.5Zm351.8 -1.9c16.5 2.6 30.7 14.1 37.1 29.9 c 3 7.7 3.7 21.6 1.4 29.5 c -2.6 9.1 -6.2 15.4 -12.4 21.6 c -25.7 25.7 -68 14.3 -78.5 -21 c -3.5 -12 -1.2 -27.9 5.6 -38.6 c 7.9 -12.5 23 -21.2 38.8 -22.4 c 0.8 0 4.4 0.4 8 1Zm-351.2 366c21.3 7.3 34.9 29.7 31.5 51.9 c -1.6 9.9 -6.8 20.4 -13.5 27.1 c -23 22.9 -61 16.6 -75.4 -12.6 c -9.1 -18.7 -5.7 -40.1 9 -55 c 12.8 -13 31.2 -17.3 48.4 -11.4ZM375 252.4c-25 4.5 -47.4 14 -66.3 28.2 c -65.3 49.1 -81.1 141.1 -35.9 208.9 c 28.6 42.8 74.6 67.5 125.7 67.5 c 72.8 0 132.9 -49.8 148.6 -123 c 3.3 -15.2 3.3 -44.8 0 -60 c -13.2 -61.5 -57.4 -106.7 -117.6 -120.2 c -11.6 -2.6 -43.2 -3.4 -54.5 -1.4Zm45 65.1c7.8 2.1 21.1 8.1 27.7 12.6 c 35.5 24.3 48.6 72.5 30.3 111.6 c -21.3 45.4 -74.1 64.2 -118.5 42 c -8.4 -4.2 -14 -8.1 -21.4 -15.1 c -27.4 -26.2 -35.2 -67.9 -19.1 -102.3 c 12.2 -26.2 34.6 -43.8 63 -49.9 c 8.5 -1.8 29.2 -1.2 38 1.1Z"/></svg>';

class HckrScreenBar extends StatelessWidget {
  final String id;
  final FFI ffi;
  final ToolbarState toolbarState;

  const HckrScreenBar(
      {Key? key,
      required this.id,
      required this.ffi,
      required this.toolbarState})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [ffi.ffiModel, ffi.qualityMonitorModel, ffi.canvasModel]),
      builder: (context, _) => Obx(() => _build(context)),
    );
  }

  Widget _build(BuildContext context) {
    if (stateGlobal.fullscreen.isTrue) {
      return const SizedBox.shrink();
    }
    final c = ffi.canvasModel;
    final layout = c.hckrLayout.value;
    final focus = c.hckrFocusDisplay.value;
    final hidden = toolbarState.hide.value;
    final pi = ffi.ffiModel.pi;
    final isSet = pi.isSet.isTrue;
    final screens = <Widget>[];
    final layoutButtons = <Widget>[];
    if (isSet) {
      final cur = CurrentDisplayState.find(id).value;
      final multi = hckrMultiDisplay(ffi);
      final allMode = cur == kAllDisplayValue;
      final inFocus = multi && allMode && layout != 'linje';
      final virtualIdx = _virtualIndexMap(pi);
      for (var i = 0; i < pi.displays.length; i++) {
        final d = pi.displays[i];
        final active = inFocus ? focus == i : cur == i;
        final vIndex = virtualIdx[i];
        screens.add(_HckrDisplayChip(
          active: active,
          tooltip: 'Skærm ${i + 1} · ${d.width}×${d.height}'
              '${vIndex != null ? ' · virtuel' : ''}',
          preview: allMode
              ? _livePreview(i)
              : Center(child: _monitorShape(d, active)),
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
        screens.add(const SizedBox(width: 4));
        screens.add(_iconButton(Icons.add, 'Ny virtuel skærm',
            _canAddVirtual(pi) ? _addVirtual : null));
      }
      if (multi) {
        layoutButtons.add(_segButton('linje', 'Linje',
            Icons.view_column_outlined, allMode && layout == 'linje'));
        layoutButtons.add(_segButton('fokus', 'Fokus',
            Icons.vertical_split_outlined, allMode && layout == 'fokus'));
      }
    }
    layoutButtons.add(_segButton('fuld', 'Fuld', Icons.fullscreen, false));

    return Container(
      height: kHckrScreenBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: Color(0x2ED9C29A))),
      ),
      child: Row(children: [
        SvgPicture.string(_hckrMarkSvg, width: 26, height: 26),
        const SizedBox(width: 10),
        const Text('HCKR',
            style: TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.4)),
        const SizedBox(width: 6),
        const Text('REMOTE',
            style:
                TextStyle(color: _muted, fontSize: 10, letterSpacing: 2.4)),
        const SizedBox(width: 16),
        if (isSet) _statusChip(pi),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: screens),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0x99120C09),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x29D9C29A)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: layoutButtons),
        ),
        const SizedBox(width: 8),
        _iconButton(Icons.folder_outlined, 'Filer', () => _openFiles(context)),
        Builder(
            builder: (ctx) => _iconButton(Icons.bolt_outlined,
                'Hurtighandlinger', () => _showActions(ctx))),
        Builder(
            builder: (ctx) => _iconButton(Icons.visibility_off_outlined,
                'Privatlivstilstand', () => _showPrivacy(ctx))),
        _iconButton(
            Icons.more_horiz,
            hidden ? 'Vis flere værktøjer' : 'Skjul flere værktøjer',
            () => toolbarState.switchHide(ffi.sessionId),
            active: !hidden),
        const SizedBox(width: 6),
        Material(
          color: _danger,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            canRequestFocus: false,
            onTap: () async {
              if (await showConnEndAuditDialogCloseCanceled(ffi: ffi)) {
                return;
              }
              closeConnection(id: id);
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text('Afslut',
                  style: TextStyle(
                      color: Color(0xFFF4EEE4),
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _statusChip(PeerInfo pi) {
    final q = ffi.qualityMonitorModel.data;
    final direct = ffi.ffiModel.direct;
    final parts = <String>[];
    if (q.delay != null && q.delay!.isNotEmpty) parts.add('${q.delay} ms');
    if (q.fps != null && q.fps!.isNotEmpty) parts.add('${q.fps} fps');
    if (direct != null) parts.add(direct ? 'Direkte' : 'Relæ');
    final name = pi.hostname.isNotEmpty ? pi.hostname : id;
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0x8C120C09),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0x24D9C29A)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: direct == false
                  ? const Color(0xFFD9A24A)
                  : const Color(0xFF8FBF8A)),
        ),
        const SizedBox(width: 8),
        Text(name,
            style: const TextStyle(
                color: _text, fontSize: 12, fontWeight: FontWeight.w600)),
        if (parts.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text(parts.join(' · '),
              style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ]),
    );
  }

  Widget _livePreview(int i) {
    final textureId = ffi.textureModel.getTextureId(i);
    return Container(
      color: Colors.black,
      child: Obx(() => Texture(
            textureId: textureId.value,
            filterQuality: FilterQuality.low,
          )),
    );
  }

  void _openFiles(BuildContext context) {
    final connToken = bind.sessionGetConnToken(sessionId: ffi.sessionId);
    connect(context, id,
        loginMethod: bind.sessionGetCommonSync(
                sessionId: ffi.sessionId, key: 'login_method', param: '') ??
            '',
        isFileTransfer: true,
        connToken: connToken);
  }

  void _showActions(BuildContext context) {
    final items = toolbarControls(context, id, ffi)
        .where((m) => m.onPressed != null)
        .toList();
    _showMenu(
        context,
        items
            .map((m) => PopupMenuItem<VoidCallback>(
                value: m.onPressed,
                child: DefaultTextStyle.merge(
                    style: const TextStyle(color: _text, fontSize: 13),
                    child: m.child)))
            .toList());
  }

  void _showPrivacy(BuildContext context) {
    final items = toolbarPrivacyMode(PrivacyModeState.find(id), context, id, ffi);
    if (items.isEmpty) return;
    _showMenu(
        context,
        items
            .map((m) => PopupMenuItem<VoidCallback>(
                value: m.onChanged == null ? null : () => m.onChanged!(!m.value),
                enabled: m.onChanged != null,
                child: Row(children: [
                  Icon(m.value ? Icons.check_box : Icons.check_box_outline_blank,
                      size: 16, color: _accent),
                  const SizedBox(width: 8),
                  DefaultTextStyle.merge(
                      style: const TextStyle(color: _text, fontSize: 13),
                      child: m.child),
                ])))
            .toList());
  }

  void _showMenu(BuildContext context, List<PopupMenuEntry<VoidCallback>> items) {
    if (items.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pos = box.localToGlobal(Offset(0, box.size.height + 6));
    showMenu<VoidCallback>(
      context: context,
      color: const Color(0xFF241912),
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx + 1, pos.dy + 1),
      items: items,
    ).then((cb) => cb?.call());
  }

  // Maps display index -> index for sessionToggleVirtualDisplay.
  Map<int, int> _virtualIndexMap(PeerInfo pi) {
    final res = <int, int>{};
    if (!showVirtualDisplayMenu(ffi)) return res;
    final n = pi.displays.length;
    if (pi.isRustDeskIdd) {
      final used = List<int>.from(pi.RustDeskVirtualDisplays)..sort();
      final k = used.length < n ? used.length : n;
      for (var j = 0; j < k; j++) {
        res[n - k + j] = used[j];
      }
    } else if (pi.isAmyuniIdd) {
      final count = pi.amyuniVirtualDisplayCount;
      final k = count < n ? count : n;
      for (var j = 0; j < k; j++) {
        res[n - k + j] = 0;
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

  Widget _segButton(String layout, String label, IconData icon, bool active) {
    return Material(
      color: active ? _accent : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        canRequestFocus: false,
        onTap: () => hckrSetLayout(ffi, layout),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: active ? _onAccent : _text),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: active ? _onAccent : _text,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, String tooltip, VoidCallback? onTap,
      {bool active = false}) {
    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Material(
          color: active ? _accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            canRequestFocus: false,
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x38D9C29A)),
              ),
              child: Icon(icon,
                  size: 18,
                  color: onTap == null
                      ? _muted
                      : (active ? _onAccent : _text)),
            ),
          ),
        ),
      ),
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
        border: Border.all(color: _accent, width: 1.4),
      ),
    );
  }
}

class _HckrDisplayChip extends StatefulWidget {
  final bool active;
  final String tooltip;
  final Widget preview;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClose;

  const _HckrDisplayChip({
    required this.active,
    required this.tooltip,
    required this.preview,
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
    final showClose = _hover && widget.onClose != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Tooltip(
        message: widget.tooltip,
        waitDuration: const Duration(milliseconds: 600),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: 84,
              height: 50,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: widget.active
                        ? _accent
                        : (_hover
                            ? const Color(0x66EDE6DA)
                            : const Color(0x24EDE6DA)),
                    width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Stack(fit: StackFit.expand, children: [
                  Container(color: _chipBg, child: widget.preview),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: widget.active
                            ? _accent
                            : const Color(0xD9120C09),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(widget.label,
                          style: TextStyle(
                              color: widget.active ? _onAccent : _text,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  if (showClose)
                    Positioned(
                      right: 3,
                      top: 3,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                              color: _danger, shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 13, color: Color(0xFFF4EEE4)),
                        ),
                      ),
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
