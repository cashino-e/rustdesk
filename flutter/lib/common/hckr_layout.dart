// HCKR Remote: line / focus / full layouts for multi-display sessions.
import 'package:get/get.dart';

import '../common.dart';
import '../consts.dart';
import '../models/model.dart';
import '../models/state_model.dart';

bool hckrMultiDisplay(FFI ffi) {
  final pi = ffi.ffiModel.pi;
  return pi.isSupportMultiDisplay && pi.displays.length > 1;
}

void hckrSetLayout(FFI ffi, String layout, {int? display}) {
  final pi = ffi.ffiModel.pi;
  final c = ffi.canvasModel;
  final wantFull = layout == 'fuld';
  if (stateGlobal.fullscreen.isTrue != wantFull) {
    stateGlobal.setFullscreen(wantFull);
  }
  if (!hckrMultiDisplay(ffi)) {
    if (display != null &&
        display != pi.currentDisplay &&
        display >= 0 &&
        display < pi.displays.length) {
      openMonitorInTheSameTab(display, ffi, pi, updateCursorPos: false);
    }
    return;
  }
  if (display != null) {
    c.hckrFocusDisplay.value = display;
  } else if (pi.currentDisplay >= 0 && pi.currentDisplay != kAllDisplayValue) {
    c.hckrFocusDisplay.value = pi.currentDisplay;
  }
  c.hckrLayout.value = layout;
  if (pi.currentDisplay != kAllDisplayValue) {
    openMonitorInTheSameTab(kAllDisplayValue, ffi, pi, updateCursorPos: false);
  } else {
    c.hckrRefreshLayout();
  }
}
