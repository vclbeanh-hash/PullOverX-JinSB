from pathlib import Path
import json
root=Path(__file__).resolve().parent
if (root/'tweaks/PullOverX/package.json').exists() and json.loads((root/'tweaks/PullOverX/package.json').read_text())['version'] != '0.1.0':
    raise SystemExit("Historical 0.1.0 importer. Use python3 build.py for current releases.")
s=(root/'upstream/upstream-tweak.js').read_text()
def sub(old,new):
    global s
    assert s.count(old)==1, (s.count(old),old[:100])
    s=s.replace(old,new)
sub('// PullOver Pro for jinsb, iOS 27.','// PullOverX-inspired standalone script port for jinsb, iOS 27.\n// GPL-3.0. Derived from Jond_ie PullOver Pro 1.1.2, with selected behaviors ported\n// from mlgm66/jinsb 2.2.1-mlgm (native PullOverX, GPL-3.0). Not an official mlgm build.\n// Adapted 2027-01-01: square handle, nub ratio, slots, activation guard, screenshot option.')
sub('const VERSION = "1.1.2";','const VERSION = "0.1.0";')
sub('const HANDLE = [80, 34];                    // its last 30 points are off the edge\nconst ROW = HANDLE[1];                      // QuickSwitch: one app','const HANDLE = [34, 34];                    // square handle, 34–50pt (mlgm POHandle)\nconst MENU_WIDTH = 80;\nconst ROW = 34;                             // independent of handle size')
sub('const left = () => !!pref("leftHanded");','''const left = () => !!pref("leftHanded");
const numberPref = (key, fallback, min, max) => {
  const raw = pref(key), n = raw === null || raw === undefined || raw === "" ? fallback : Number(raw);
  return clamp(Number.isFinite(n) ? n : fallback, min, max);
};
// POHandle.m: visible width is size * (1 - hidden percentage / 100).
// Keep at least 10 visible points because scripts cannot override native hit-testing.
const nubVisible = () => Math.min(HANDLE[0], Math.max(10, Math.round(HANDLE[0] * (1 - numberPref("nubHiddenPercentage", 67, 0, 80) / 100))));
const guardActive = () => !open && nubbed && !!pref("handleActivationGuard");''')
sub('"com.johndie.pullover." + ++made','"com.vclbeanh.pulloverx.jinsb." + ++made')
sub('function startIdle() {\n  const id = ++idleId;\n  if (pref("autoNub")) after(Number(pref("autoNubTime")) || 5, () => { if (id === idleId && on && !open && !menu) setNubbed(true, true); });\n}','''function startIdle(minimum = 0) {
  const id = ++idleId;
  if (pref("autoNub")) after(Math.max(0.1, minimum, numberPref("autoNubTime", 5, 0, 120)), () => {
    if (id === idleId && on && !open && !menu && !drag) setNubbed(true, true);
  });
}
function revealGuardedHandle() {
  setNubbed(false);
  startIdle(2); // mlgm's minimum reveal interval
}''')
sub('const apps = new Set(), count = Number(pref("recentApps")) || 5;','const apps = new Set(), count = Math.floor(numberPref("recentApps", 12, 1, 99));')
sub('const reach = H * travel() / W, apps = quickSwitchApps().slice(0, Math.floor(reach / ROW));','const reach = H * travel() / W, slots = Math.floor(numberPref("quickSwitchAppSlots", 8, 1, 24));\n  const apps = quickSwitchApps().slice(0, Math.min(slots, Math.floor(reach / ROW)));')
sub('const y = up ? shownY + ROW - height : shownY, x = left() ? travel() - 30 : 0;','const y = clamp(up ? shownY + ROW - height : shownY, 0, Math.max(0, H - height)), x = left() ? travel() - 30 : 0;')
sub('[x, y, HANDLE[0], height]','[x, y, MENU_WIDTH, height]')
sub('[0, i * ROW, HANDLE[0], ROW]','[0, i * ROW, MENU_WIDTH, ROW]')
sub('left() ? HANDLE[0] - 26 : 8','left() ? MENU_WIDTH - 26 : 8')
sub('m.x + HANDLE[0]','m.x + MENU_WIDTH')
sub('const l = left(), x = (l ? travel() - 30 : 0) + (nubbed ? (l ? -40 : 40) : 0);','const l = left(), visible = nubbed ? nubVisible() : HANDLE[0];\n  const x = l ? travel() - (HANDLE[0] - visible) : MARGIN - visible;')
sub('''  const l = left(), inset = nubbed ? 5 : 14;
  placeHandle(handleY);
  ui.blur.layer().call("setCornerRadius:", nubbed ? 6 : HANDLE[1] / 2);
  ui.icon.call("setFrame:", [l ? HANDLE[0] - 24 - inset : inset, 5, 24, 24]);''','''  placeHandle(handleY);
  const radius = HANDLE[0] * (nubbed ? 6 : 8) / 34, icon = HANDLE[0] - 10;
  ui.handle.layer().call("setCornerRadius:", radius);
  ui.blur.call("setFrame:", [0, 0, HANDLE[0], HANDLE[1]]);
  ui.blur.layer().call("setCornerRadius:", radius);
  ui.icon.call("setFrame:", [5, 5, icon, icon]);''')
sub('const l = left(), height = H * travel() / W;\n  ui.slider','const l = left(), height = H * travel() / W;\n  HANDLE[0] = HANDLE[1] = numberPref("handleSize", 34, 34, 50);\n  ui.slider')
sub('const hide = !on || isLocked || (landscape && !!pref("hideInLandscape"));','const hide = !on || isLocked || landscape; // native rotation/hosting is not portable; fail closed in landscape')
sub('if (hide && (open || menu)) close();','if (hide && (open || menu || drag || hosted)) { drag = null; close(); }')
sub('g.setName_(name);','g.setName_("pox." + name);')
sub('"com.johndie.pullover.jinsb"','"com.vclbeanh.pulloverx.jinsb"')
sub('ui.handle.setAccessibilityLabel_("PullOver");','ui.handle.setAccessibilityLabel_("PullOverX");')
sub('const name = drag ? "pan" : recognizer.name();              // a drag asks for as little as it can\n  if (!["tap", "pan", "hold", "backdrop"].includes(name)) return orig();','''const tag = recognizer.name();
  if (typeof tag !== "string" || !tag.startsWith("pox.")) return orig();
  const name = tag.slice(4);
  if (!["tap", "pan", "hold", "backdrop"].includes(name)) return orig();
  if (!on || !ui || ui.hidden) return;''')
sub('if (name === "tap") { if (open) close(); else show(); }','if (name === "tap") { if (open) close(); else if (guardActive()) revealGuardedHandle(); else show(); }')
sub('drag = { sideways, y: shownY };','drag = { sideways, y: shownY, guarded: sideways && guardActive() && (left() ? speed[0] > 0 : speed[0] < 0) };')
sub('const toward = left() ? 1 : -1, pulled = moved[0] * toward, progress = clamp((open ? 1 : 0) + pulled / travel(), 0, 1);','''const toward = left() ? 1 : -1, pulled = moved[0] * toward, progress = clamp((open ? 1 : 0) + pulled / travel(), 0, 1);
  if (drag.guarded) {
    if (pulled > 8) setNubbed(false);
    if (ended || cancelled) {
      drag = null;
      if (cancelled) setNubbed(true);
      else if (pulled > 8) revealGuardedHandle();
      else startIdle();
    }
    return true;
  }''')
# Optional screenshot-hide behavior from native mlgm implementation; generation guards repeated captures.
sub('function refresh() { if (!ui) return; favorites = null; closeNow(); layout(); updateVisibility(locked()); if (on) startIdle(); }','''let captureGeneration = 0;
hook("SpringBoard", "takeScreenshot", (self, orig) => {
  if (!on || !ui || ui.hidden || !pref("hideOnScreenshot")) return orig();
  const capture = ++captureGeneration;
  try {
    ui.handle.setHidden_(true);
    ui.handle.call("setAlpha:", 0);
    const transaction = cls("CATransaction");
    if (transaction) transaction.call("flush");
  } catch (e) { log("PullOverX screenshot:", String(e)); }
  try { return orig(); }
  finally { after(0.5, () => {
    if (capture !== captureGeneration || !ui) return;
    try { ui.handle.setHidden_(false); ui.handle.call("setAlpha:", 1); }
    catch (e) { log("PullOverX restore:", String(e)); }
  }); }
});
function refresh() { if (!ui) return; favorites = null; closeNow(); layout(); updateVisibility(locked()); if (on) startIdle(); }''')
s=s.replace('PullOver Pro:', 'PullOverX:').replace('log("PullOver Pro",', 'log("PullOverX",')
(root/'tweaks/PullOverX/tweak.js').write_text(s)
p=json.loads((root/'upstream/upstream-package.json').read_text())
p.update(id="com.vclbeanh.pulloverx.jinsb",name="PullOverX (Script Beta)",version="0.1.0",author="c1d3r, mlgm, Jond_ie; unofficial adaptation",description="Unofficial GPL script adaptation of selected PullOverX behaviors. Portrait floating apps, QuickSwitch, handle geometry and guard. Not the full native mlgm build.")
prefs=p['prefs']
for x in prefs:
    if x.get('key')=='recentApps': x.update(default=12,max=99)
    if x.get('key')=='autoNubTime': x.update(min=0,max=120)
prefs=[x for x in prefs if x.get('key')!='hideInLandscape']
prefs.extend([
    dict(key="quickSwitchAppSlots",title="QuickSwitch application slots (limited by space)",kind="slider",default=8,min=1,max=24,step=1),
    dict(key="handleSize",title="Handle size (pt)",kind="slider",default=34,min=34,max=50,step=1),
    dict(key="nubHiddenPercentage",title="Hidden portion (%)",kind="slider",default=67,min=0,max=80,step=1),
    dict(key="handleActivationGuard",title="Reveal shrunken handle before opening",kind="switch",default=False),
    dict(key="hideOnScreenshot",title="Hide handle for screenshots (experimental)",kind="switch",default=False),
    dict(kind="note",title="Portrait only: the native mlgm rotation, URL routing, split session and app picker are not implemented. Do not enable alongside another PullOver tweak. Tested using a mock, not a real device.")
])
p['prefs']=prefs
(root/'tweaks/PullOverX/package.json').write_text(json.dumps(p,ensure_ascii=False,indent=2)+'\n')
