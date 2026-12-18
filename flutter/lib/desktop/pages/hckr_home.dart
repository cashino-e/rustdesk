// HCKR Remote: start page with device cards, recent sessions and security.
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';

const Color _bg = Color(0xFF120C09);
const Color _card = Color(0xB32B1E17);
const Color _cardSoft = Color(0x732B1E17);
const Color _accent = Color(0xFFD9C29A);
const Color _onAccent = Color(0xFF1C1410);
const Color _text = Color(0xFFEDE6DA);
const Color _muted = Color(0xFFBDB2A2);
const Color _faint = Color(0xFFA89D8D);
const Color _border = Color(0x1FEDE6DA);

class HckrHome extends StatefulWidget {
  final VoidCallback onClassic;

  const HckrHome({Key? key, required this.onClassic}) : super(key: key);

  @override
  State<HckrHome> createState() => _HckrHomeState();
}

class _HckrHomeState extends State<HckrHome> {
  final _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    gFFI.recentPeersModel.addListener(_refresh);
    gFFI.favoritePeersModel.addListener(_refresh);
    bind.mainLoadRecentPeers();
    bind.mainLoadFavPeers();
  }

  @override
  void dispose() {
    gFFI.recentPeersModel.removeListener(_refresh);
    gFFI.favoritePeersModel.removeListener(_refresh);
    _idController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<Peer> _devices() {
    final seen = <String>{};
    final res = <Peer>[];
    for (final p in [
      ...gFFI.favoritePeersModel.peers,
      ...gFFI.recentPeersModel.peers
    ]) {
      if (seen.add(p.id)) res.add(p);
    }
    return res.take(9).toList();
  }

  void _connect(String id, {bool files = false}) {
    final v = id.replaceAll(' ', '').trim();
    if (v.isEmpty) return;
    connect(context, v, isFileTransfer: files);
  }

  @override
  Widget build(BuildContext context) {
    final devices = _devices();
    return Container(
      color: _bg,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 24),
                if (devices.isEmpty)
                  _emptyHint()
                else
                  LayoutBuilder(builder: (context, c) {
                    final cols = c.maxWidth > 900
                        ? 3
                        : c.maxWidth > 560
                            ? 2
                            : 1;
                    final w = (c.maxWidth - (cols - 1) * 18) / cols;
                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: devices
                          .map((p) => SizedBox(width: w, child: _deviceCard(p)))
                          .toList(),
                    );
                  }),
                const SizedBox(height: 28),
                _securityChips(),
              ],
            ),
          ),
        ),
        const SizedBox(width: 28),
        SizedBox(width: 300, child: _sessions()),
      ]),
    );
  }

  Widget _header() {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('Dine enheder',
              style: TextStyle(
                  color: _text,
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                  height: 1.05)),
          SizedBox(height: 6),
          Text('Favoritter og seneste forbindelser.',
              style: TextStyle(color: _muted, fontSize: 14)),
        ]),
      ),
      SizedBox(
        width: 260,
        height: 44,
        child: TextField(
          controller: _idController,
          style: const TextStyle(color: _text, fontSize: 14),
          cursorColor: _accent,
          onSubmitted: (v) => _connect(v),
          decoration: InputDecoration(
            hintText: 'IP eller ID, fx 100.115.46.57',
            hintStyle: const TextStyle(color: _faint, fontSize: 13),
            filled: true,
            fillColor: const Color(0xFF241912),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0x33D9C29A))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _accent)),
          ),
        ),
      ),
      const SizedBox(width: 8),
      _button('Forbind', () => _connect(_idController.text), primary: true),
      const SizedBox(width: 8),
      Tooltip(
        message: 'Klassisk RustDesk-forside',
        child: IconButton(
          onPressed: widget.onClassic,
          icon: const Icon(Icons.swap_horiz, color: _muted),
        ),
      ),
    ]);
  }

  Widget _emptyHint() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: const Text(
          'Ingen enheder endnu. Skriv en Tailscale-IP ovenfor og forbind – '
          'så dukker enheden op her.',
          style: TextStyle(color: _muted, fontSize: 14)),
    );
  }

  Widget _deviceCard(Peer p) {
    final isFav = gFFI.favoritePeersModel.peers.any((e) => e.id == p.id);
    final name = p.alias.isNotEmpty
        ? p.alias
        : (p.hostname.isNotEmpty ? p.hostname : p.id);
    final isTailscale = p.id.startsWith('100.');
    final sub = [
      p.id,
      if (p.username.isNotEmpty) p.username,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isFav ? const Color(0x80D9C29A) : _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(_platformIcon(p.platform), color: _accent, size: 34),
          const Spacer(),
          if (isTailscale) _pill('Tailscale'),
          if (isFav) ...[
            const SizedBox(width: 6),
            const Icon(Icons.star, color: _accent, size: 18),
          ],
        ]),
        const SizedBox(height: 16),
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: _text, fontSize: 26, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: _button('Forbind', () => _connect(p.id), primary: true)),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Filer',
            child: _iconBox(Icons.folder_outlined,
                () => _connect(p.id, files: true)),
          ),
        ]),
      ]),
    );
  }

  Widget _sessions() {
    final recent = gFFI.recentPeersModel.peers.take(8).toList();
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _cardSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Seneste sessioner',
            style: TextStyle(
                color: _text, fontSize: 22, fontWeight: FontWeight.w600)),
        const SizedBox(height: 14),
        if (recent.isEmpty)
          const Text('Ingen endnu.',
              style: TextStyle(color: _faint, fontSize: 13)),
        ...recent.map((p) => InkWell(
              onTap: () => _connect(p.id),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0x14EDE6DA)))),
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              p.alias.isNotEmpty
                                  ? p.alias
                                  : (p.hostname.isNotEmpty
                                      ? p.hostname
                                      : p.id),
                              style:
                                  const TextStyle(color: _text, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(p.id,
                              style:
                                  const TextStyle(color: _faint, fontSize: 12)),
                        ]),
                  ),
                  const Icon(Icons.chevron_right, color: _faint, size: 18),
                ]),
              ),
            )),
      ]),
    );
  }

  Widget _securityChips() {
    final whitelist = bind.mainGetOptionSync(key: kOptionWhitelist);
    final hasWhitelist = whitelist.isNotEmpty && whitelist != ',';
    final permanent =
        bind.mainGetOptionSync(key: kOptionVerificationMethod) ==
            'use-permanent-password';
    final direct = bind.mainGetOptionSync(key: kOptionDirectServer) == 'Y';
    return Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: Text('SIKKERHED',
                style:
                    TextStyle(color: _muted, fontSize: 11, letterSpacing: 2)),
          ),
          _statusChip('IP-whitelist', hasWhitelist),
          _statusChip('Permanent adgangskode', permanent),
          _statusChip('Direkte IP-adgang', direct),
        ]);
  }

  Widget _statusChip(String label, bool on) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: on ? const Color(0x1FD9C29A) : const Color(0x14EDE6DA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(on ? Icons.check : Icons.close,
            size: 14, color: on ? _accent : _faint),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(color: on ? _accent : _faint, fontSize: 13)),
      ]),
    );
  }

  Widget _pill(String label) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0x14EDE6DA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
    );
  }

  Widget _button(String label, VoidCallback onTap, {bool primary = false}) {
    return Material(
      color: primary ? _accent : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  color: primary ? _onAccent : _text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x40D9C29A)),
          ),
          child: Icon(icon, color: _text, size: 18),
        ),
      ),
    );
  }

  IconData _platformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'android':
      case 'ios':
        return Icons.phone_iphone;
      case 'mac os':
      case 'macos':
        return Icons.laptop_mac;
      default:
        return Icons.desktop_windows_outlined;
    }
  }
}
