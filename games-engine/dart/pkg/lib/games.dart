// Written by games-engine/dart from the shared games of KJT. Never change this file by hand.
// Copyright (C) 2026, 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
// ignore_for_file: type=lint, unused_element, unused_local_variable, unused_field, dead_code, unnecessary_cast
import 'hx.dart';

class kg_Game {
  dynamic a;
  dynamic p;
  dynamic t = 0.0;
  dynamic over = false;
  dynamic id = '';
  dynamic start() {  }
  dynamic step(dynamic l_dt) { return false; }
  dynamic idle(dynamic l_dt) {  }
  dynamic draw(dynamic l_w, dynamic l_h) {  }
  dynamic down(dynamic l_x, dynamic l_y) {  }
  dynamic move(dynamic l_x, dynamic l_y) {  }
  dynamic up(dynamic l_x, dynamic l_y) {  }
  dynamic key(dynamic l_k) { return false; }
  dynamic size(dynamic l_w, dynamic l_h) {  }
  dynamic leave() {  }
  dynamic help() { return ''; }
  dynamic info() { return ''; }
  dynamic menu() { return <dynamic>[]; }
  dynamic back() { return false; }
  dynamic grabs() { return false; }
  dynamic wheelZoom(dynamic l_x, dynamic l_y) { return false; }
  dynamic zoom(dynamic l_f, dynamic l_x, dynamic l_y) {  }
  void nw_kg_Game(dynamic l_a) { (this.a = l_a);
(this.p = l_a.p); }
}
class kg_Arcade extends kg_Game {
  dynamic score = 0;
  dynamic run = false;
  dynamic flashT = 0.0;
  dynamic level3(dynamic l_e, dynamic l_m, dynamic l_h) { if ((this.a.level == 'easy')) { return l_e; } else { if ((this.a.level == 'medium')) { return l_m; } else { return l_h; } } }
  dynamic card(dynamic l_icon, dynamic l_title, dynamic l_lines, dynamic l_go, dynamic l_f) { dynamic l_gthis = this;
dynamic l_tmp = this.a;
dynamic l_tmp__1 = this.a.T(l_title, null);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_lines.length)) { dynamic l_l = hxGet(l_lines, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, this.a.ref(l_l)); } }
l_tmp.show(l_icon, l_tmp__1, HxArr.join(l_g, '\n\n'), <dynamic>[<String, dynamic>{'t': hxAdd('▶ ', this.a.T(l_go, null)), 'f': () { l_gthis.a.shut();
(l_gthis.run = true);
l_f(); }, 'main': true}], null, null); }
  dynamic best(dynamic l_low, dynamic l_v, dynamic l_show) { dynamic l_b = this.a.best(this.id, this.a.level, l_v, l_low);
if ((hxField(l_b, 'fresh') == true)) { return hxAdd('🌟 ', this.a.T('A new personal best!', null)); } else { return hxAdd(hxAdd(this.a.T('Your best', null), ': '), l_show(hxField(l_b, 'best'))); } }
  dynamic bar(dynamic l_l) { dynamic l_x = 10.0;
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_s = hxGet(l_l, l_g);
(l_g = l_g + 1);
dynamic l_w = (this.p.width(l_s, 15, true) + 20);
dynamic l_e = ((this.a.rtl == true) ? ((this.a.w - l_x) - l_w) : l_x);
this.a.box(l_e, (this.a.top + 10), l_w, 32, 16, (-855638017));
this.a.txt(l_s, (l_e + (l_w / 2)), (this.a.top + 26), 15, (-12901272), true, null, null);
(l_x = (l_x + (l_w + 6))); } } }
  void nw_kg_Arcade(dynamic l_a) { nw_kg_Game(l_a); }
}
class kg_Manna extends kg_Arcade {
  dynamic bx = 0.5;
  dynamic want = 0.5;
  dynamic it = <dynamic>[];
  dynamic day = 1;
  dynamic got = 0;
  dynamic left = 0.0;
  dynamic sp = 0.0;
  dynamic met = 0;
  dynamic tgt = 8;
  dynamic shake = 0.0;
  dynamic pop = <dynamic>[];
  dynamic keyD = 0.0;
  dynamic told = false;
  dynamic start() { this.scoreOff();
this.card('🍞', 'Manna from Heaven', <dynamic>['God fed His people in the desert with bread from heaven.', 'Move the basket to catch the manna. Gather what you need each day: extra manna spoils!', 'Exodus 16'], 'Start', this.begin); }
  dynamic scoreOff() { (this.score = 0); }
  dynamic begin() { (this.it = <dynamic>[]);
(this.got = 0);
(this.sp = 0.5);
(this.told = false);
dynamic l_b = hxInt(this.level3(8, 12, 16));
(this.tgt = ((this.day == 6) ? (l_b * 2) : l_b));
(this.left = ((this.day == 6) ? 32 : 22));
if ((this.day == 6)) { this.a.say(this.a.T('Day 6: gather a double portion for the Sabbath!', null), 3); }
this.a.sound('bell', 0.6); }
  dynamic help() { return this.a.T('Move the basket to catch the manna. Gather what you need each day: extra manna spoils!', null); }
  dynamic ground() { return ((this.a.h - this.a.bottom) - kg_U.min(70, (this.a.h * 0.1))); }
  dynamic bw() { return (kg_U.min((this.a.w * 0.3), 150) * this.level3(1, 0.86, 0.74)); }
  dynamic step(dynamic l_dt) { dynamic l_gthis = this;
if ((!(this.run == true) || (this.over == true))) { return false; }
(this.left = (this.left - l_dt));
(this.sp = (this.sp - l_dt));
(this.shake = (this.shake - l_dt));
(this.want = kg_U.clamp((this.want + ((this.keyD * l_dt) * 1.6)), 0, 1));
(this.keyD = (this.keyD * HxMath.exp(((-l_dt) * 5))));
(this.bx = (this.bx + ((this.want - this.bx) * kg_U.min(1, (l_dt * 18)))));
if (((this.sp <= 0) && (this.left > 1.2))) { { dynamic l_r = kg_U.rnd();
dynamic l_k = ((l_r < this.level3(0, 0.15, 0.22)) ? 2 : ((l_r < this.level3(0.06, 0.25, 0.34)) ? 1 : 0));
HxArr.push(this.it, <String, dynamic>{'x': kg_U.between(0.05, 0.95), 'y': -.05, 'v': ((kg_U.between(0.85, 1.25) * this.level3(0.2, 0.27, 0.36)) * ((l_k == 2) ? 1.15 : 1)), 'k': l_k, 'r': (kg_U.rnd() * 6)});
(this.sp = ((kg_U.between(0.6, 1.3) / this.level3(1, 1.4, 1.9)) * ((this.day == 6) ? 0.62 : 1))); } }
dynamic l_g = (this.ground() / this.a.h);
dynamic l_half = ((this.bw() / 2) / this.a.w);
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.it;
while ((l_g__2 < l_g__3.length)) { dynamic l_v = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
(hxPut(l_v, 'y', (hxField(l_v, 'y') + (hxField(l_v, 'v') * l_dt))));
dynamic l_tmp;
if ((((hxField(l_v, 'y') > (l_g - 0.045)) && (hxField(l_v, 'y') < (l_g + 0.02))) && (HxMath.abs((hxField(l_v, 'x') - l_gthis.bx)) < (l_half + 0.02)))) { { dynamic l_s = '';
if ((hxField(l_v, 'k') == 2)) { { (l_gthis.score = ((l_gthis.score > 2) ? (l_gthis.score - 2) : 0));
(l_gthis.shake = 0.4);
l_gthis.a.sound('hit', null);
(l_s = '−2'); } } else { if ((l_gthis.got >= l_gthis.tgt)) { { (l_gthis.score = ((l_gthis.score > 1) ? (l_gthis.score - 1) : 0));
l_gthis.a.sound('miss', 0.6);
(l_s = '−1');
if (!(l_gthis.told == true)) { { (l_gthis.told = true);
l_gthis.a.say(l_gthis.a.T('You have enough! Extra manna spoils (Exodus 16:20).', null), 2.5); } } } } else { { dynamic l_v__1 = ((hxField(l_v, 'k') == 1) ? 2 : 1);
(l_gthis.got = (l_gthis.got + l_v__1));
(l_gthis.score = (l_gthis.score + l_v__1));
l_gthis.a.sound('collect', null);
(l_s = hxAdd('+', l_v__1));
if ((l_gthis.got >= l_gthis.tgt)) { { l_gthis.a.say(l_gthis.a.T('Enough for today! Only gather what you need.', null), 2.2);
l_gthis.a.sound('good', null); } } } } }
HxArr.push(l_gthis.pop, <String, dynamic>{'x': hxField(l_v, 'x'), 'y': (l_g - 0.06), 's': l_s, 't': 0});
(l_tmp = false); } } else { (l_tmp = (hxField(l_v, 'y') < 1.05)); }
if ((l_tmp == true)) { HxArr.push(l_g__1, l_v); } } }
(this.it = l_g__1);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.pop;
while ((l_g__4 < l_g__5.length)) { dynamic l_q = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
(hxPut(l_q, 't', (hxField(l_q, 't') + l_dt))); } }
dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
dynamic l_g__8 = this.pop;
while ((l_g__7 < l_g__8.length)) { dynamic l_v__2 = hxGet(l_g__8, l_g__7);
(l_g__7 = l_g__7 + 1);
if ((hxField(l_v__2, 't') < 0.9)) { HxArr.push(l_g__6, l_v__2); } } }
(this.pop = l_g__6);
if ((this.left <= 0)) { { (this.run = false);
this.night(); } }
return true; }
  dynamic night() { dynamic l_gthis = this;
dynamic l_ok = (this.got >= this.tgt);
if ((l_ok == true)) { hxPost(this.met, this.met = this.met + 1); }
if ((this.day < 6)) { { hxPost(this.day, this.day = this.day + 1);
this.card(((l_ok == true) ? '✅' : '🌙'), ((l_ok == true) ? 'You gathered what your family needs.' : 'Not quite enough today, but God provides again tomorrow.'), <dynamic>[hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('🍞 ', this.got), ' / '), this.tgt), '   ⭐ '), this.score)], 'Keep going', this.begin);
return null; } }
this.a.show('🙏', this.a.T('Day 7: The Sabbath', null), hxAdd(hxAdd(this.a.T('No manna falls today. God gave a double portion yesterday so that everyone can rest (Exodus 16:26).', null), '\n\n'), this.a.T('What will you do?', null)), <dynamic>[<String, dynamic>{'t': hxAdd('🙏 ', this.a.T('Rest with my family', null)), 'f': () { l_gthis.a.shut();
(l_gthis.score = (l_gthis.score + 5));
l_gthis.end(); }, 'main': true}, <String, dynamic>{'t': this.a.T('Go out and gather anyway', null), 'f': () { l_gthis.a.show('🏜️', l_gthis.a.T('There is nothing to gather', null), l_gthis.a.T('Some people went out on the Sabbath and found nothing (Exodus 16:27). God asks us to rest.', null), <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Rest with my family', null), 'f': () { l_gthis.a.shut();
l_gthis.end(); }, 'main': true}], null, null); }, 'main': false}], null, null); }
  dynamic end() { dynamic l_b = this.best(false, this.score, (dynamic l_x) { return hxAdd('⭐ ', hxInt(l_x)); });
dynamic l_t = hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('⭐ ', this.score), ' · 🍞 '), this.met), ' / 6\n'), l_b);
if ((this.met >= 5)) { this.a.won(l_t, null, null); } else { this.a.lost(l_t, null, null); } }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
dynamic l_g = this.ground();
this.p.save();
if ((this.shake > 0)) { this.p.move((HxMath.sin((this.shake * 70)) * 5), 0); }
this.p.begin();
this.p.round((-10), 0, (l_w + 20), l_h, 0);
this.p.grad(false, 0, 0, 0, (l_h * 0.8), <dynamic>[(-9459240), (-9824), (-4142)], <dynamic>[0, 0.62, 1], false);
dynamic l_sx = (l_w * ((this.a.rtl == true) ? 0.18 : 0.82));
this.a.disc(l_sx, (l_h * 0.2), 46, 1157625544);
this.a.disc(l_sx, (l_h * 0.2), 30, (-3144));
{ dynamic l_g__1 = 0;
while ((l_g__1 < 9)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_y = ((l_h * 0.08) + ((l_i * l_h) * 0.052));
dynamic l_r = ((20 + (HxMath.sin(((this.a.now * 0.8) + (l_i * 1.3))) * 4)) + ((l_i < 3) ? (12 - (l_i * 4)) : 0));
this.a.disc(((l_w * 0.14) + (HxMath.sin(((this.a.now * 0.5) + l_i)) * 5)), l_y, l_r, (-1445385)); } }
dynamic l_dune; l_dune = (dynamic l_y0, dynamic l_amp, dynamic l_c0, dynamic l_c1, dynamic l_ph) { l_gthis.p.begin();
l_gthis.p.to((-10), l_y0);
dynamic l_x = 0.0;
while ((l_x < (l_w + 60))) { l_gthis.p.quad((l_x + 30), (l_y0 - (l_amp * HxMath.sin(((l_x * 0.011) + l_ph)))), (l_x + 60), (l_y0 - ((l_amp * 0.6) * HxMath.sin((((l_x + 60) * 0.009) + l_ph)))));
(l_x = (l_x + 60)); }
l_gthis.p.line((l_w + 10), l_h);
l_gthis.p.line((-10), l_h);
l_gthis.p.close();
l_gthis.p.grad(false, 0, (l_y0 - l_amp), 0, l_h, <dynamic>[l_c0, l_c1], <dynamic>[0, 1], false); };
l_dune((l_h * 0.6), (l_h * 0.07), (-1460109), (-2581934), 1);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 6)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_x__1 = ((l_w * (l_i__1 + 0.5)) / 6);
dynamic l_y__1 = ((l_h * 0.665) + ((hxMod(l_i__1, 2) * l_h) * 0.03));
dynamic l_z = kg_U.min((l_w * 0.07), 34);
this.a.oval(l_x__1, (l_y__1 + 2), (l_z * 1.3), (l_z * 0.2), 1146105872);
this.a.poly(<dynamic>[(l_x__1 - l_z), l_y__1, l_x__1, (l_y__1 - (l_z * 1.15)), (l_x__1 + l_z), l_y__1], ((hxMod(l_i__1, 2) == 0) ? (-7447750) : (-4617638)));
this.a.poly(<dynamic>[(l_x__1 - (l_z * 0.24)), l_y__1, l_x__1, (l_y__1 - (l_z * 0.6)), (l_x__1 + (l_z * 0.24)), l_y__1], (-12967406));
this.a.seg(l_x__1, (l_y__1 - (l_z * 1.15)), l_x__1, (l_y__1 - (l_z * 1.35)), (-10864096), 2); } }
l_dune((l_h * 0.74), (l_h * 0.035), (-799602), (-2514337), 3.2);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.it;
while ((l_g__3 < l_g__4.length)) { dynamic l_i__2 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_x__2 = (hxField(l_i__2, 'x') * l_w);
dynamic l_y__2 = (hxField(l_i__2, 'y') * l_h);
if ((hxField(l_i__2, 'k') == 0)) { { dynamic l_c = ((this.got >= this.tgt) ? (-3286624) : (-789));
this.a.disc(l_x__2, l_y__2, 15, 872415231);
this.p.begin();
this.p.arc(l_x__2, l_y__2, 11, 9, 0, 6.283185307179586);
this.p.grad(true, (l_x__2 - 3), (l_y__2 - 3), 15, 0, <dynamic>[l_c, (-1716070)], <dynamic>[0, 1], false); } } else { if ((hxField(l_i__2, 'k') == 1)) { { this.p.save();
this.p.move(l_x__2, l_y__2);
this.p.turn((HxMath.sin(((this.a.now * 9) + hxField(l_i__2, 'r'))) * 0.2));
this.a.txt('🐦', 0, 0, 32, (-14016707), null, null, null);
this.p.restore(); } } else { { { dynamic l_an = ((this.a.now * 5) + hxField(l_i__2, 'r'));
this.a.disc((l_x__2 + (HxMath.cos(l_an) * 12)), ((l_y__2 + (HxMath.sin(l_an) * 7)) + 8), 11.0, (-1717211588)); }
{ dynamic l_an__1 = (((this.a.now * 5) + hxField(l_i__2, 'r')) + 1.25);
this.a.disc((l_x__2 + (HxMath.cos(l_an__1) * 12)), (((l_y__2 + (HxMath.sin(l_an__1) * 7)) - 4) + 8), 9.7, (-1717211588)); }
{ dynamic l_an__2 = (((this.a.now * 5) + hxField(l_i__2, 'r')) + 2.5);
this.a.disc((l_x__2 + (HxMath.cos(l_an__2) * 12)), (((l_y__2 + (HxMath.sin(l_an__2) * 7)) - 8) + 8), 8.4, (-1717211588)); }
{ dynamic l_an__3 = (((this.a.now * 5) + hxField(l_i__2, 'r')) + 3.75);
this.a.disc((l_x__2 + (HxMath.cos(l_an__3) * 12)), (((l_y__2 + (HxMath.sin(l_an__3) * 7)) - 12) + 8), 7.1, (-1717211588)); }
{ dynamic l_an__4 = (((this.a.now * 5) + hxField(l_i__2, 'r')) + 5.0);
this.a.disc((l_x__2 + (HxMath.cos(l_an__4) * 12)), (((l_y__2 + (HxMath.sin(l_an__4) * 7)) - 16) + 8), 5.8, (-1717211588)); } } } } } }
dynamic l_b = this.bw();
dynamic l_x__3 = (this.bx * l_w);
dynamic l_y__3 = (l_g - 8);
dynamic l_bh = (l_b * 0.36);
this.a.oval(l_x__3, (l_y__3 + l_bh), (l_b * 0.48), 8, 1145053192);
this.p.begin();
this.p.arc(l_x__3, (l_y__3 + 2), (l_b * 0.36), (l_b * 0.34), 3.141592653589793, 6.283185307179586);
this.p.stroke((-8762084), 5);
dynamic l_fill = kg_U.min(1, (this.got / this.tgt));
if ((this.got > 0)) { this.a.oval(l_x__3, l_y__3, ((l_b * 0.44) * (0.5 + (0.5 * l_fill))), (6 + (10 * l_fill)), (-1827)); }
this.p.begin();
this.p.to((l_x__3 - (l_b / 2)), l_y__3);
this.p.line((l_x__3 + (l_b / 2)), l_y__3);
this.p.quad((l_x__3 + (l_b * 0.46)), (l_y__3 + l_bh), (l_x__3 + (l_b * 0.3)), (l_y__3 + l_bh));
this.p.line((l_x__3 - (l_b * 0.3)), (l_y__3 + l_bh));
this.p.quad((l_x__3 - (l_b * 0.46)), (l_y__3 + l_bh), (l_x__3 - (l_b / 2)), l_y__3);
this.p.close();
this.p.grad(false, l_x__3, l_y__3, l_x__3, (l_y__3 + l_bh), <dynamic>[(-3568827), (-8565986)], <dynamic>[0, 1], false);
{ this.a.seg((l_x__3 - (l_b * 0.459999999999999964)), (l_y__3 + (l_bh / 4)), (l_x__3 + (l_b * 0.459999999999999964)), (l_y__3 + (l_bh / 4)), 1716529672, 2);
this.a.seg((l_x__3 - (l_b * 0.43)), (l_y__3 + ((l_bh * 2) / 4)), (l_x__3 + (l_b * 0.43)), (l_y__3 + ((l_bh * 2) / 4)), 1716529672, 2);
this.a.seg((l_x__3 - (l_b * 0.4)), (l_y__3 + ((l_bh * 3) / 4)), (l_x__3 + (l_b * 0.4)), (l_y__3 + ((l_bh * 3) / 4)), 1716529672, 2); }
{ this.a.seg((l_x__3 + (((-3) * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + (((-3) * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + (((-2) * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + (((-2) * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + (((-1) * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + (((-1) * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + ((0 * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + ((0 * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + (l_b * 0.13)), (l_y__3 + 2), (l_x__3 + (l_b * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + ((2 * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + ((2 * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2);
this.a.seg((l_x__3 + ((3 * l_b) * 0.13)), (l_y__3 + 2), (l_x__3 + ((3 * l_b) * 0.1)), ((l_y__3 + l_bh) - 2), 1157620392, 2); }
this.a.seg((l_x__3 - (l_b / 2)), l_y__3, (l_x__3 + (l_b / 2)), l_y__3, (-10602990), 5);
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.pop;
while ((l_g__5 < l_g__6.length)) { dynamic l_q = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
this.p.save();
this.p.alpha((1 - hxField(l_q, 't')));
this.a.halo(hxField(l_q, 's'), (hxField(l_q, 'x') * l_w), ((hxField(l_q, 'y') * l_h) - (hxField(l_q, 't') * 46)), 24, ((HxStr.charAt(hxField(l_q, 's'), 0) == '+') ? (-3160) : (-25466)), (-1439031800), 5, null);
this.p.restore(); } }
this.p.restore();
this.bar(<dynamic>[hxAdd(hxAdd('☀️ ', this.day), ' / 6'), hxAdd(hxAdd(hxAdd('🍞 ', kg_U.min(this.got, this.tgt)), ' / '), this.tgt), hxAdd('⏱ ', HxMath.ceil(kg_U.max(0, this.left))), hxAdd('⭐ ', this.score)]); }
  dynamic down(dynamic l_x, dynamic l_y) { (this.want = (l_x / this.a.w)); }
  dynamic move(dynamic l_x, dynamic l_y) { (this.want = (l_x / this.a.w)); }
  dynamic key(dynamic l_k) { if ((l_k == 'ArrowLeft')) { (this.keyD = (-1)); } else { if ((l_k == 'ArrowRight')) { (this.keyD = 1); } else { return false; } }
return true; }
  void nw_kg_Manna(dynamic l_a) { nw_kg_Arcade(l_a); }
}
class kg_Jonah extends kg_Arcade {
  dynamic stage = 1;
  dynamic y = 0.6;
  dynamic ty = 0.6;
  dynamic vy = 0.0;
  dynamic ob = <dynamic>[];
  dynamic sp = 1.0;
  dynamic hearts = 5;
  dynamic pr = 0;
  dynamic hurt = 0.0;
  dynamic s = 0.0;
  dynamic left = 32.0;
  dynamic bolt = 3.0;
  dynamic spark = <dynamic>[];
  dynamic got = 0.0;
  dynamic start() { dynamic l_gthis = this;
(this.hearts = hxInt(this.level3(5, 4, 3)));
this.card('⛵', 'Jonah’s Voyage', <dynamic>['God sent a great storm when Jonah ran away.', 'Hold your finger where the boat should go. Avoid the rocks and the waves, and gather the ⭐ prayers.', 'Jonah 1–2'], 'Set sail', () { (l_gthis.left = 34);
l_gthis.a.sound('bell', 0.6); }); }
  dynamic help() { return this.a.T('Hold your finger where the boat should go. Avoid the rocks and the waves, and gather the ⭐ prayers.', null); }
  dynamic top0() { if ((this.stage == 1)) { return 0.4; } else { return 0.2; } }
  dynamic bot0() { if ((this.stage == 1)) { return 0.9; } else { return 0.84; } }
  dynamic px() { return kg_U.min((this.a.w * 0.24), 190); }
  dynamic surf(dynamic l_x, dynamic l_row) { return ((HxMath.sin((((l_x * 0.012) + (this.s * 2.2)) + (l_row * 1.7))) * 9) + (HxMath.sin((((l_x * 0.027) - (this.s * 1.4)) + l_row)) * 4)); }
  dynamic step(dynamic l_dt) { dynamic l_gthis = this;
if ((!(this.run == true) || (this.over == true))) { return false; }
dynamic l_spd = (this.level3(190, 245, 310) * (1 + ((1 - (this.left / 34)) * 0.35)));
(this.s = (this.s + l_dt));
(this.left = (this.left - l_dt));
(this.sp = (this.sp - l_dt));
(this.hurt = (this.hurt - l_dt));
(this.bolt = (this.bolt - l_dt));
if ((this.got > 0)) { (this.got = (this.got - l_dt)); }
this.a.loop('sea', ((this.stage == 1) ? 1 : 0.3));
this.a.loop('wind', ((this.stage == 1) ? 0.8 : 0));
this.a.loop('rain', ((this.stage == 1) ? 0.6 : 0));
if (((this.stage == 1) && (this.bolt <= 0))) { { (this.bolt = kg_U.between(4, 8));
this.a.sound('thunder', 0.7); } }
dynamic l_o = this.y;
(this.y = (this.y + ((kg_U.clamp(this.ty, ((this.stage == 1) ? 0.4 : 0.2), ((this.stage == 1) ? 0.9 : 0.84)) - this.y) * kg_U.min(1, (l_dt * 6.5)))));
(this.vy = ((this.y - l_o) / l_dt));
if (((this.sp <= 0) && (this.left > 2))) { { dynamic l_k; if ((kg_U.rnd() < 0.38)) { l_k = 0; } else { if ((this.stage == 1)) { { 
l_k = ((kg_U.rnd() < 0.55) ? 1 : 2); } } else { l_k = 3; } }
HxArr.push(this.ob, <String, dynamic>{'x': (this.a.w + 50), 'y': kg_U.between(((this.stage == 1) ? 0.4 : 0.2), ((this.stage == 1) ? 0.9 : 0.84)), 'k': l_k, 's': kg_U.between(0.85, 1.25), 'p': (kg_U.rnd() * 6)});
(this.sp = (this.level3(1.1, 0.8, 0.58) * kg_U.between(0.65, 1.3))); } }
dynamic l_X = kg_U.min((this.a.w * 0.24), 190);
dynamic l_Y = (this.y * this.a.h);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.ob;
while ((l_g__1 < l_g__2.length)) { dynamic l_v = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
(hxPut(l_v, 'x', (hxField(l_v, 'x') - ((l_spd * l_dt) * ((hxField(l_v, 'k') == 2) ? 1.25 : 1)))));
dynamic l_d = kg_U.hyp((hxField(l_v, 'x') - l_X), ((hxField(l_v, 'y') * l_gthis.a.h) - l_Y));
dynamic l_tmp;
if (((hxField(l_v, 'k') == 0) && (l_d < 46))) { { hxPost(l_gthis.pr, l_gthis.pr = l_gthis.pr + 1);
(l_gthis.got = 0.5);
l_gthis.a.sound('collect', null);
HxArr.push(l_gthis.spark, <String, dynamic>{'x': l_X, 'y': l_Y, 't': 0});
(l_tmp = false); } } else { { if ((((hxField(l_v, 'k') > 0) && (l_gthis.hurt <= 0)) && (l_d < (20 + (20 * hxField(l_v, 's')))))) { { hxPost(l_gthis.hearts, l_gthis.hearts = l_gthis.hearts - 1);
(l_gthis.hurt = 1.4);
l_gthis.a.sound('hit', null);
if ((l_gthis.hearts <= 0)) { { (l_gthis.over = true);
l_gthis.p.still();
l_gthis.a.lost(hxAdd(hxAdd(hxAdd('⭐ ', l_gthis.pr), '\n'), l_gthis.best(false, l_gthis.pr, (dynamic l_x) { return hxAdd('⭐ ', hxInt(l_x)); })), null, null); } } } }
(l_tmp = (hxField(l_v, 'x') > (-80))); } }
if ((l_tmp == true)) { HxArr.push(l_g, l_v); } } }
(this.ob = l_g);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.spark;
while ((l_g__3 < l_g__4.length)) { dynamic l_q = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
(hxPut(l_q, 't', (hxField(l_q, 't') + l_dt))); } }
dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
dynamic l_g__7 = this.spark;
while ((l_g__6 < l_g__7.length)) { dynamic l_v__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if ((hxField(l_v__1, 't') < 0.6)) { HxArr.push(l_g__5, l_v__1); } } }
(this.spark = l_g__5);
if (((this.left <= 0) && !(this.over == true))) { { (this.ob = <dynamic>[]);
if ((this.stage == 1)) { { (this.run = false);
this.p.still();
this.a.sound('splash', null);
(this.stage = 2);
(this.y = (this.ty = 0.5));
(this.left = 26);
(this.s = 0);
this.card('🐋', 'A great fish!', <dynamic>['The sailors threw Jonah into the sea, and God sent a great fish to swallow him.', 'Inside the fish, Jonah prayed. Keep gathering prayers and avoid the bones!'], 'Keep going', () {  }); } } else { { this.a.sound('splash', null);
dynamic l_sc = (this.pr + (this.hearts * 2));
this.a.won(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('The fish spat Jonah out onto dry land. “Salvation is of the LORD” (Jonah 2:9).', null), '\n⭐ '), this.pr), ' · ❤️ '), this.hearts), '\n'), this.best(false, l_sc, (dynamic l_x__1) { return hxAdd('⭐ ', hxInt(l_x__1)); })), null, null); } } } }
return true; }
  dynamic leave() { this.p.still(); }
  dynamic draw(dynamic l_w, dynamic l_h) { if ((this.stage == 1)) { { this.a.shade(0, 0, l_w, (l_h * 0.45), 0, (-15064528), (-10785921));
if (((this.bolt > 3.6) && (this.run == true))) { { this.a.box(0, 0, l_w, l_h, 0, 822083544);
dynamic l_x = (l_w * 0.7);
dynamic l_q_0 = l_x;
dynamic l_q_1 = 0.0;
dynamic l_q_2 = (l_x - 16);
dynamic l_q_3 = (l_h * 0.12);
dynamic l_q_4 = (l_x + 8);
dynamic l_q_5 = (l_h * 0.14);
dynamic l_q_6 = (l_x - 14);
dynamic l_q_7 = (l_h * 0.32);
this.p.begin();
this.p.to(l_q_0, l_q_1);
{ this.p.line(l_q_2, l_q_3);
this.p.line(l_q_4, l_q_5);
this.p.line(l_q_6, l_q_7); }
this.p.stroke((-1072), 3.5); } }
{ dynamic l_g = 0;
while ((l_g < 8)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_x__1 = (hxMod(((hxMod(((l_i * 173) - (this.s * 26)), (l_w + 260)) + l_w) + 260), (l_w + 260)) - 130);
dynamic l_z = (44 + (hxMod(l_i, 3) * 16));
{ this.a.disc((l_x__1 + ((0 * l_z) * 0.6)), ((l_h * (0.05 + (hxMod(l_i, 4) * 0.05))) + (hxMod(0, 2) * 8)), (l_z * 0.62), ((hxMod(l_i, 2) == 0) ? (-13879738) : (-12958376)));
this.a.disc((l_x__1 + (l_z * 0.6)), ((l_h * (0.05 + (hxMod(l_i, 4) * 0.05))) + (hxMod(1, 2) * 8)), (l_z * 0.62), ((hxMod(l_i, 2) == 0) ? (-13879738) : (-12958376)));
this.a.disc((l_x__1 + ((2 * l_z) * 0.6)), ((l_h * (0.05 + (hxMod(l_i, 4) * 0.05))) + (hxMod(2, 2) * 8)), (l_z * 0.62), ((hxMod(l_i, 2) == 0) ? (-13879738) : (-12958376)));
this.a.disc((l_x__1 + ((3 * l_z) * 0.6)), ((l_h * (0.05 + (hxMod(l_i, 4) * 0.05))) + (hxMod(3, 2) * 8)), (l_z * 0.62), ((hxMod(l_i, 2) == 0) ? (-13879738) : (-12958376))); } } }
this.a.shade(0, (l_h * 0.34), l_w, (l_h * 0.66), 0, (-13670776), (-16047048));
{ dynamic l_g__1 = 0;
while ((l_g__1 < 7)) { dynamic l_r = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_yy = (l_h * (0.35 + (l_r * 0.095)));
this.p.begin();
this.p.to((-20), (l_h + 10));
this.p.line((-20), (l_yy + this.surf(0, l_r)));
dynamic l_x__2 = 0.0;
while ((l_x__2 <= (l_w + 24))) { this.p.line(l_x__2, (l_yy + this.surf((l_x__2 + ((this.s * 60) * (1 + (l_r * 0.25)))), l_r)));
(l_x__2 = (l_x__2 + 24)); }
this.p.line((l_w + 24), (l_h + 10));
this.p.close();
this.p.fill(kg_U.mixC((-12616029), (-15913916), (l_r / 6)), false);
this.p.begin();
(l_x__2 = 0);
this.p.to(0, (l_yy + this.surf(((this.s * 60) * (1 + (l_r * 0.25))), l_r)));
while ((l_x__2 <= (l_w + 24))) { this.p.line(l_x__2, (l_yy + this.surf((l_x__2 + ((this.s * 60) * (1 + (l_r * 0.25)))), l_r)));
(l_x__2 = (l_x__2 + 24)); }
this.p.stroke(1725492472, 2);
if ((hxInt((((this.y * l_h) - (l_h * 0.35)) / (l_h * 0.095))) == l_r)) { this.actors(l_w, l_h); } } } } } else { { this.p.begin();
this.p.round(0, 0, l_w, l_h, 0);
this.p.grad(true, (l_w * 0.5), (l_h * 0.5), (kg_U.max(l_w, l_h) * 0.75), 0, <dynamic>[(-6538680), (-11922400), (-14940660)], <dynamic>[0, 0.6, 1], false);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 9)) { dynamic l_k = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_x__3 = (hxMod(((hxMod(((l_k * 150) - (this.s * 90)), (l_w + 300)) + l_w) + 300), (l_w + 300)) - 150);
this.p.begin();
this.p.arc(l_x__3, (l_h * 0.5), 60, (l_h * 0.47), -1.57079632679489656, 1.57079632679489656);
this.p.stroke(1090503352, 13);
this.p.begin();
this.p.arc((l_x__3 - 6), (l_h * 0.5), 60, (l_h * 0.47), -1.57079632679489656, 1.57079632679489656);
this.p.stroke(807403528, 8); } }
this.a.shade(0, (l_h * 0.88), l_w, (l_h * 0.12), 0, (-869308792), (-15585217));
this.actors(l_w, l_h); } }
if ((this.stage == 1)) { { this.p.begin();
{ dynamic l_g__3 = 0;
while ((l_g__3 < 70)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_x__4 = hxMod(((hxMod(((l_i__1 * 97.3) - (this.s * 260)), (l_w + 40)) + l_w) + 40), (l_w + 40));
dynamic l_yy__1 = (hxMod(((l_i__1 * 61.7) + (this.s * 720)), (l_h + 40)) - 20);
this.p.to(l_x__4, l_yy__1);
this.p.line((l_x__4 - 7), (l_yy__1 + 20)); } }
this.p.stroke(1440081650, 1.3); } }
this.bar(<dynamic>[hxAdd('❤️ ', this.hearts), hxAdd('⭐ ', this.pr), hxAdd('⏱ ', HxMath.ceil(kg_U.max(0, this.left)))]); }
  dynamic actors(dynamic l_w, dynamic l_h) { { dynamic l_g = 0;
dynamic l_g__1 = this.ob;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_x = hxField(l_q, 'x');
dynamic l_yy = (hxField(l_q, 'y') * l_h);
dynamic l_z = (24 * hxField(l_q, 's'));
if ((hxField(l_q, 'k') == 0)) { { this.a.disc(l_x, l_yy, 30, 872409482);
this.a.disc(l_x, l_yy, 20, 1442834826);
dynamic l_l = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < 10)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_r = ((hxMod(l_i, 2) == 0) ? 16.0 : 7.0);
dynamic l_an = ((((l_i * 3.141592653589793) / 5) - 1.57079632679489656) + (HxMath.sin(((this.a.now * 2) + hxField(l_q, 'p'))) * 0.2));
HxArr.push(l_l, (l_x + (HxMath.cos(l_an) * l_r)));
HxArr.push(l_l, (l_yy + (HxMath.sin(l_an) * l_r))); } }
this.a.poly(l_l, (-8346));
this.p.stroke((-4684277), 1.5); } } else { if ((hxField(l_q, 'k') == 1)) { { this.a.poly(<dynamic>[(l_x - (l_z * 1.3)), (l_yy + (l_z * 0.7)), (l_x - (l_z * 0.8)), (l_yy - (l_z * 0.4)), (l_x - (l_z * 0.2)), (l_yy - (l_z * 1.1)), (l_x + (l_z * 0.4)), (l_yy - (l_z * 0.7)), (l_x + (l_z * 0.9)), (l_yy - (l_z * 0.2)), (l_x + (l_z * 1.4)), (l_yy + (l_z * 0.7))], (-10919572));
this.a.poly(<dynamic>[(l_x - (l_z * 0.2)), (l_yy - (l_z * 1.1)), (l_x + (l_z * 0.4)), (l_yy - (l_z * 0.7)), (l_x + (l_z * 0.2)), (l_yy + (l_z * 0.7)), (l_x - (l_z * 0.5)), (l_yy + (l_z * 0.7))], (-8682095));
this.p.begin();
this.p.to((l_x - (l_z * 1.6)), (l_yy + (l_z * 0.7)));
this.p.quad(l_x, (l_yy + (l_z * 0.35)), (l_x + (l_z * 1.7)), (l_yy + (l_z * 0.7)));
this.p.stroke((-855638017), 4); } } else { if ((hxField(l_q, 'k') == 2)) { { this.p.begin();
this.p.to((l_x - (l_z * 1.5)), (l_yy + (l_z * 0.8)));
this.p.quad((l_x - (l_z * 0.9)), (l_yy - (l_z * 1.5)), (l_x + (l_z * 0.6)), (l_yy - (l_z * 1.1)));
this.p.quad((l_x - (l_z * 0.2)), (l_yy - (l_z * 0.5)), (l_x + (l_z * 0.3)), (l_yy + (l_z * 0.8)));
this.p.close();
this.p.grad(false, l_x, (l_yy - (l_z * 1.3)), l_x, (l_yy + (l_z * 0.8)), <dynamic>[(-3413770), (-12944220)], <dynamic>[0, 1], false);
this.p.stroke((-855638017), 2.5); } } else { { this.p.save();
this.p.move(l_x, l_yy);
this.p.turn((HxMath.sin(((this.a.now * 1.6) + hxField(l_q, 'p'))) * 0.5));
this.a.seg(0, (-l_z), 0, l_z, (-727342), 8);
{ { dynamic l_k = (-1);
this.a.disc((-5), (l_k * l_z), 7, (-727342));
this.a.disc(5, (l_k * l_z), 7, (-727342)); }
{ dynamic l_k__1 = 1;
this.a.disc((-5), (l_k__1 * l_z), 7, (-727342));
this.a.disc(5, (l_k__1 * l_z), 7, (-727342)); } }
this.p.restore(); } } } } } }
if (((this.hurt > 0) && (hxMod(hxInt((this.hurt * 10)), 2) == 1))) { return null; }
dynamic l_x__1 = kg_U.min((this.a.w * 0.24), 190);
dynamic l_yy__1 = (this.y * l_h);
dynamic l_lean = (kg_U.clamp((this.vy * 0.5), -.3, 0.3) + (HxMath.sin((this.a.now * 2.2)) * 0.06));
this.p.save();
this.p.move(l_x__1, l_yy__1);
this.p.turn(l_lean);
if ((this.got > 0)) { this.a.disc(0, (-10), 52, kg_U.al((-5750), this.got)); }
if ((this.stage == 1)) { { this.a.seg(0, (-6), 0, (-60), (-10665929), 5);
this.p.begin();
this.p.to(3, (-58));
this.p.quad((40 + (HxMath.sin((this.a.now * 5)) * 4)), (-38), 3, (-12));
this.p.close();
this.p.grad(false, 0, (-58), 40, (-12), <dynamic>[(-2080), (-2507130)], <dynamic>[0, 1], false);
this.p.stroke((-7706058), 1.5);
this.p.begin();
this.p.to((-42), (-10));
this.p.quad(0, 2, 44, (-14));
this.p.quad(34, 18, 16, 18);
this.p.line((-22), 18);
this.p.quad((-38), 16, (-42), (-10));
this.p.close();
this.p.grad(false, 0, (-12), 0, 18, <dynamic>[(-4752571), (-9814500)], <dynamic>[0, 1], false);
this.p.stroke((-11916784), 2);
this.a.disc((-20), (-17), 7, (-1522528));
this.p.begin();
this.p.arc((-20), (-14), 7, 6, 0, 3.141592653589793);
this.p.fill((-9811406), false);
this.a.box((-28), (-10), 16, 12, 5, (-8695873)); } } else { { this.p.begin();
this.p.to((-16), 26);
this.p.quad((-18), (-14), 0, (-16));
this.p.quad(18, (-14), 16, 26);
this.p.close();
this.p.fill((-8695873), false);
this.a.disc(0, (-24), 12, (-1522528));
this.p.begin();
this.p.arc(0, (-19), 11, 12, 0, 3.141592653589793);
this.p.fill((-9811406), false);
this.p.begin();
this.p.arc(0, (-27), 12, 10, 3.141592653589793, 6.283185307179586);
this.p.fill((-9811406), false);
this.a.seg(10, 0, 22, (-14), (-1522528), 6);
this.a.seg((-10), 0, (-22), (-14), (-1522528), 6); } }
this.p.restore();
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.spark;
while ((l_g__3 < l_g__4.length)) { dynamic l_q__1 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
this.a.ring(hxField(l_q__1, 'x'), hxField(l_q__1, 'y'), (24 + (hxField(l_q__1, 't') * 70)), kg_U.al((-5750), (1 - (hxField(l_q__1, 't') / 0.6))), 3); } } }
  dynamic down(dynamic l_x, dynamic l_yy) { (this.ty = (l_yy / this.a.h)); }
  dynamic move(dynamic l_x, dynamic l_yy) { (this.ty = (l_yy / this.a.h)); }
  dynamic key(dynamic l_k) { if ((l_k == 'ArrowUp')) { (this.ty = kg_U.clamp((this.ty - 0.13), ((this.stage == 1) ? 0.4 : 0.2), ((this.stage == 1) ? 0.9 : 0.84))); } else { if ((l_k == 'ArrowDown')) { (this.ty = kg_U.clamp((this.ty + 0.13), ((this.stage == 1) ? 0.4 : 0.2), ((this.stage == 1) ? 0.9 : 0.84))); } else { return false; } }
return true; }
  void nw_kg_Jonah(dynamic l_a) { nw_kg_Arcade(l_a); }
}
class kg_Two extends kg_Arcade {
  static dynamic AN = <dynamic>['🐑', '🐄', '🐘', '🦒', '🦁', '🐎', '🐪', '🐓', '🐇', '🐢', '🦊', '🐻', '🐒', '🦓', '🦌', '🐖'];
  dynamic mob = <dynamic>[];
  dynamic fly = <dynamic>[];
  dynamic kinds;
  dynamic sel = (-1);
  dynamic n = 0;
  dynamic pairs = 0;
  dynamic miss = 0;
  dynamic sp = 0.3;
  dynamic goal = 8;
  dynamic mx = 5;
  dynamic T0 = 0.0;
  dynamic bump = 0.0;
  dynamic wob = 0.0;
  dynamic start() { dynamic l_gthis = this;
(this.goal = hxInt(this.level3(8, 12, 16)));
(this.mx = hxInt(this.level3(5, 4, 3)));
(this.kinds = HxArr.slice(kg_U.shuffle(kg_Two.AN), 0, hxInt(this.level3(6, 9, 12))));
this.card('🐾', 'Two by Two', <dynamic>['The animals came to Noah two by two (Genesis 7:9).', 'Tap an animal, then tap its partner, to send them into the ark together. Don’t let a single animal reach the ark alone!'], 'Open the ark', () { l_gthis.a.sound('bell', 0.6); }); }
  dynamic help() { return this.a.T('Tap an animal, then tap its partner, to send them into the ark together. Don’t let a single animal reach the ark alone!', null); }
  dynamic ly(dynamic l_l) { return (this.a.h * (0.46 + (l_l * 0.125))); }
  dynamic door() { return <dynamic>[(this.a.w - kg_U.min((this.a.w * 0.17), 130)), (this.a.h * 0.5)]; }
  dynamic endX() { return (this.a.w - kg_U.min((this.a.w * 0.3), 240)); }
  dynamic step(dynamic l_dt) { if ((!(this.run == true) || (this.over == true))) { return false; }
(this.T0 = (this.T0 + l_dt));
(this.sp = (this.sp - l_dt));
(this.bump = (this.bump - l_dt));
(this.wob = (this.wob - l_dt));
if (((this.sp <= 0) && ((this.mob.length / 2) < (3 + this.level3(0, 1, 2))))) { { dynamic l_k = kg_U.pick(this.kinds);
dynamic l_l = kg_U.ri(0, 3);
dynamic l_id = (this.n = this.n + 1);
dynamic l_q = (this.a.w * this.level3(0.055, 0.072, 0.092));
HxArr.push(this.mob, <String, dynamic>{'id': l_id, 'k': l_k, 'lane': l_l, 'x': (-30), 'v': (l_q * kg_U.between(0.8, 1.2)), 'p': (kg_U.rnd() * 6)});
HxArr.push(this.mob, <String, dynamic>{'id': l_id, 'k': l_k, 'lane': hxMod((l_l + kg_U.ri(1, 3)), 4), 'x': ((-40) - kg_U.between(40, 160)), 'v': (l_q * kg_U.between(0.8, 1.2)), 'p': (kg_U.rnd() * 6)});
(this.sp = (kg_U.between(1.2, 2.4) / (1 + (this.T0 / 90)))); } }
dynamic l_lost = (-1);
{ dynamic l_g = 0;
dynamic l_g__1 = this.mob;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((hxPut(l_m, 'x', (hxField(l_m, 'x') + ((hxField(l_m, 'v') * (1 + (this.T0 / 120))) * l_dt)))) > this.endX())) { (l_lost = hxField(l_m, 'id')); } } }
if ((l_lost >= 0)) { { if ((((this.sel >= 0) && (hxGet(this.mob, this.sel) != null)) && (hxField(hxGet(this.mob, this.sel), 'id') == l_lost))) { (this.sel = (-1)); }
dynamic l_c = ((this.sel >= 0) ? hxGet(this.mob, this.sel) : null);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.mob;
while ((l_g__3 < l_g__4.length)) { dynamic l_v = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_v, 'id') != l_lost)) { HxArr.push(l_g__2, l_v); } } }
(this.mob = l_g__2);
(this.sel = ((l_c == null) ? (-1) : HxArr.indexOf(this.mob, l_c, null)));
hxPost(this.miss, this.miss = this.miss + 1);
(this.bump = 0.5);
this.a.sound('hit', null);
this.a.say(this.a.T('Noah sends it back to find its partner!', null), 1.6);
if ((this.miss >= this.mx)) { { (this.over = true);
this.a.lost(hxAdd(hxAdd(hxAdd('🐾 ', this.pairs), ' / '), this.goal), null, null);
return true; } } } }
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.fly;
while ((l_g__5 < l_g__6.length)) { dynamic l_f = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
(hxPut(l_f, 't', (hxField(l_f, 't') + (l_dt * 1.3)))); } }
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
dynamic l_g__9 = this.fly;
while ((l_g__8 < l_g__9.length)) { dynamic l_v__1 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
if ((hxField(l_v__1, 't') < 1)) { HxArr.push(l_g__7, l_v__1); } } }
(this.fly = l_g__7);
if (((this.pairs >= this.goal) && (this.fly.length == 0))) { { dynamic l_s = hxInt(this.T0);
this.a.won(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('The ark is full!', null), ' '), kg_U.clock(l_s)), '\n'), this.best(true, l_s, (dynamic l_x) { return kg_U.clock(l_x); })), null, null); } }
return true; }
  dynamic draw(dynamic l_w, dynamic l_h) { this.a.shade(0, 0, l_w, (l_h * 0.42), 0, (-8413768), (-2299406));
{ dynamic l_g = 0;
while ((l_g < 6)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = (hxMod(((l_i * 190) + (this.a.now * 9)), (l_w + 200)) - 100);
{ this.a.disc(l_x, ((l_h * (0.07 + (hxMod(l_i, 3) * 0.055))) + (hxMod(0, 2) * 7)), 22, ((hxMod(l_i, 2) == 0) ? (-8153944) : (-4931121)));
this.a.disc((l_x + 24), ((l_h * (0.07 + (hxMod(l_i, 3) * 0.055))) + (hxMod(1, 2) * 7)), 22, ((hxMod(l_i, 2) == 0) ? (-8153944) : (-4931121)));
this.a.disc((l_x + 48), ((l_h * (0.07 + (hxMod(l_i, 3) * 0.055))) + (hxMod(2, 2) * 7)), 22, ((hxMod(l_i, 2) == 0) ? (-8153944) : (-4931121)));
this.a.disc((l_x + 72), ((l_h * (0.07 + (hxMod(l_i, 3) * 0.055))) + (hxMod(3, 2) * 7)), 22, ((hxMod(l_i, 2) == 0) ? (-8153944) : (-4931121))); } } }
this.p.begin();
this.p.to(0, (l_h * 0.36));
this.p.quad((l_w * 0.25), (l_h * 0.27), (l_w * 0.5), (l_h * 0.36));
this.p.quad((l_w * 0.8), (l_h * 0.26), l_w, (l_h * 0.34));
this.p.line(l_w, l_h);
this.p.line(0, l_h);
this.p.close();
this.p.grad(false, 0, (l_h * 0.3), 0, l_h, <dynamic>[(-6501513), (-11564475)], <dynamic>[0, 1], false);
{ this.a.box(0, ((this.a.h * 0.46) + 16), (this.endX() + 40), 9, 4, 862997024);
this.a.box(0, ((this.a.h * 0.585) + 16), (this.endX() + 40), 9, 4, 862997024);
this.a.box(0, ((this.a.h * 0.71) + 16), (this.endX() + 40), 9, 4, 862997024);
this.a.box(0, ((this.a.h * 0.835) + 16), (this.endX() + 40), 9, 4, 862997024); }
dynamic l_d = this.door();
dynamic l_aw = kg_U.min((l_w * 0.34), 300);
dynamic l_x0 = (l_w - (l_aw * 0.72));
dynamic l_x1 = (l_w + (l_aw * 0.3));
dynamic l_b = (l_h * 0.9);
dynamic l_t = (l_h * 0.2);
dynamic l_hull = (l_h * 0.56);
this.p.save();
if ((this.bump > 0)) { this.p.move((HxMath.sin((this.bump * 60)) * 3), 0); }
this.a.shade((l_x0 + (l_aw * 0.12)), (l_h * 0.33), ((l_x1 - l_x0) - (l_aw * 0.2)), (l_hull - (l_h * 0.32)), 4, (-4158898), (-6987474));
{ { dynamic l_wx = (l_x0 + (l_aw * 0.3));
if (((((l_h * 0.42) < (hxGet(l_d, 1) - 42)) || ((l_wx + (l_aw * 0.1)) < (hxGet(l_d, 0) - 30))) || (l_wx > (hxGet(l_d, 0) + 34)))) { this.a.box(l_wx, (l_h * 0.37), (l_aw * 0.1), (l_h * 0.05), 3, (-12967406)); } }
{ dynamic l_wx__1 = (l_x0 + (l_aw * 0.52));
if (((((l_h * 0.42) < (hxGet(l_d, 1) - 42)) || ((l_wx__1 + (l_aw * 0.1)) < (hxGet(l_d, 0) - 30))) || (l_wx__1 > (hxGet(l_d, 0) + 34)))) { this.a.box(l_wx__1, (l_h * 0.37), (l_aw * 0.1), (l_h * 0.05), 3, (-12967406)); } }
{ dynamic l_wx__2 = (l_x0 + (l_aw * 0.74));
if (((((l_h * 0.42) < (hxGet(l_d, 1) - 42)) || ((l_wx__2 + (l_aw * 0.1)) < (hxGet(l_d, 0) - 30))) || (l_wx__2 > (hxGet(l_d, 0) + 34)))) { this.a.box(l_wx__2, (l_h * 0.37), (l_aw * 0.1), (l_h * 0.05), 3, (-12967406)); } } }
this.a.poly(<dynamic>[(l_x0 + (l_aw * 0.02)), (l_h * 0.345), (l_x0 + (l_aw * 0.5)), l_t, l_x1, l_t, l_x1, (l_h * 0.345)], (-8763614));
this.a.poly(<dynamic>[(l_x0 + (l_aw * 0.02)), (l_h * 0.345), (l_x0 + (l_aw * 0.5)), l_t, (l_x0 + (l_aw * 0.5)), (l_t + 8), (l_x0 + (l_aw * 0.07)), (l_h * 0.345)], (-6528463));
this.p.begin();
this.p.to((l_x0 - (l_aw * 0.1)), (l_hull - (l_h * 0.06)));
this.p.line(l_x1, (l_hull - (l_h * 0.06)));
this.p.line(l_x1, l_b);
this.p.line((l_x0 + (l_aw * 0.12)), l_b);
this.p.quad((l_x0 - (l_aw * 0.06)), (l_b - (l_h * 0.08)), (l_x0 - (l_aw * 0.1)), (l_hull - (l_h * 0.06)));
this.p.close();
this.p.grad(false, 0, (l_hull - (l_h * 0.06)), 0, l_b, <dynamic>[(-5672901), (-10536937)], <dynamic>[0, 1], false);
{ { dynamic l_y = ((l_hull - (l_h * 0.06)) + (((l_b - l_hull) + (l_h * 0.06)) / 6));
this.a.seg((l_x0 - (l_aw * 0.07)), l_y, l_x1, l_y, 1429215237, 2.5); }
{ dynamic l_y__1 = ((l_hull - (l_h * 0.06)) + ((2 * ((l_b - l_hull) + (l_h * 0.06))) / 6));
this.a.seg((l_x0 - (l_aw * 0.0400000000000000078)), l_y__1, l_x1, l_y__1, 1429215237, 2.5); }
{ dynamic l_y__2 = ((l_hull - (l_h * 0.06)) + ((3 * ((l_b - l_hull) + (l_h * 0.06))) / 6));
this.a.seg((l_x0 - (l_aw * 0.0100000000000000089)), l_y__2, l_x1, l_y__2, 1429215237, 2.5); }
{ dynamic l_y__3 = ((l_hull - (l_h * 0.06)) + ((4 * ((l_b - l_hull) + (l_h * 0.06))) / 6));
this.a.seg((l_x0 - (l_aw * -0.01999999999999999)), l_y__3, l_x1, l_y__3, 1429215237, 2.5); }
{ dynamic l_y__4 = ((l_hull - (l_h * 0.06)) + ((5 * ((l_b - l_hull) + (l_h * 0.06))) / 6));
this.a.seg((l_x0 - (l_aw * -0.0499999999999999889)), l_y__4, l_x1, l_y__4, 1429215237, 2.5); } }
this.a.box((hxGet(l_d, 0) - 24), (hxGet(l_d, 1) - 38), 52, 80, 24, (-14019062));
this.a.box((hxGet(l_d, 0) - 20), (hxGet(l_d, 1) - 34), 44, 74, 21, (-11916782));
this.a.poly(<dynamic>[(hxGet(l_d, 0) - 24), (hxGet(l_d, 1) + 42), (hxGet(l_d, 0) + 24), (hxGet(l_d, 1) + 42), (hxGet(l_d, 0) - 20), ((this.a.h * 0.835) + 18), (hxGet(l_d, 0) - 84), ((this.a.h * 0.835) + 18)], (-7710164));
{ dynamic l_g__1 = 1;
while ((l_g__1 < 6)) { dynamic l_k = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_q = (l_k / 6);
this.a.seg(((hxGet(l_d, 0) - 19) - (60 * l_q)), ((hxGet(l_d, 1) + 42) + ((((this.a.h * 0.835) - 24) - hxGet(l_d, 1)) * l_q)), ((hxGet(l_d, 0) + 19) - (44 * l_q)), ((hxGet(l_d, 1) + 42) + ((((this.a.h * 0.835) - 24) - hxGet(l_d, 1)) * l_q)), 2000691208, 2.5); } }
this.a.seg((hxGet(l_d, 0) - 24), (hxGet(l_d, 1) + 42), (hxGet(l_d, 0) - 84), ((this.a.h * 0.835) + 18), (-9813991), 3);
this.a.seg((hxGet(l_d, 0) + 24), (hxGet(l_d, 1) + 42), (hxGet(l_d, 0) - 20), ((this.a.h * 0.835) + 18), (-9813991), 3);
this.p.restore();
{ dynamic l_g__2 = 0;
while ((l_g__2 < 4)) { dynamic l_l = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.mob.length;
while ((l_g__3 < l_g__4)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_m = hxGet(this.mob, l_i__1);
if ((hxField(l_m, 'lane') != l_l)) { continue; }
dynamic l_y__5 = ((this.a.h * (0.46 + (l_l * 0.125))) - (HxMath.abs(HxMath.sin(((this.a.now * 6) + hxField(l_m, 'p')))) * 5));
dynamic l_z = 44;
this.a.oval(hxField(l_m, 'x'), ((this.a.h * (0.46 + (l_l * 0.125))) + 20), 20, 5, 1142960144);
if ((l_i__1 == this.sel)) { { this.a.disc(hxField(l_m, 'x'), l_y__5, 32, 1728045690);
this.a.ring(hxField(l_m, 'x'), l_y__5, 32, (-868018), 4); } }
this.p.save();
this.p.move(hxField(l_m, 'x'), l_y__5);
this.p.turn((HxMath.sin(((this.a.now * 6) + hxField(l_m, 'p'))) * 0.07));
this.p.scale((-1), 1);
this.a.txt(hxField(l_m, 'k'), 0, 0, l_z, (-14016707), null, null, null);
this.p.restore(); } } } }
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.fly;
while ((l_g__5 < l_g__6.length)) { dynamic l_f = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
dynamic l_k__1 = hxField(l_f, 't');
dynamic l_e = ((l_k__1 * l_k__1) * (3 - (2 * l_k__1)));
dynamic l_x__1 = (hxField(l_f, 'x') + ((hxGet(l_d, 0) - hxField(l_f, 'x')) * l_e));
dynamic l_y__6 = ((hxField(l_f, 'y') + (((hxGet(l_d, 1) + 14) - hxField(l_f, 'y')) * l_e)) - (HxMath.sin((l_k__1 * 3.141592653589793)) * 60));
this.p.save();
this.p.alpha(((l_k__1 > 0.8) ? ((1 - l_k__1) * 5) : 1));
this.a.txt(hxField(l_f, 'k'), l_x__1, l_y__6, (44 * (1 - (l_e * 0.35))), (-14016707), null, null, null);
this.p.restore(); } }
this.bar(<dynamic>[hxAdd(hxAdd(hxAdd('🐾 ', this.pairs), ' / '), this.goal), hxAdd(hxAdd(hxAdd('❌ ', this.miss), ' / '), this.mx)]); }
  dynamic down(dynamic l_x, dynamic l_y) { if ((!(this.run == true) || (this.over == true))) { return null; }
dynamic l_b = (-1);
dynamic l_bd = 46.0;
{ dynamic l_g = 0;
dynamic l_g__1 = this.mob.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_d = kg_U.hyp((hxField(hxGet(this.mob, l_i), 'x') - l_x), ((this.a.h * (0.46 + (hxField(hxGet(this.mob, l_i), 'lane') * 0.125))) - l_y));
if ((l_d < l_bd)) { { (l_bd = l_d);
(l_b = l_i); } } } }
if ((l_b < 0)) { return null; }
if (((this.sel < 0) || (this.sel == l_b))) { { (this.sel = ((this.sel == l_b) ? (-1) : l_b));
this.a.sound('step', null);
return null; } }
dynamic l_s = hxGet(this.mob, this.sel);
dynamic l_m = hxGet(this.mob, l_b);
if ((hxField(l_s, 'k') == hxField(l_m, 'k'))) { { { { dynamic l_q = l_s;
HxArr.push(this.fly, <String, dynamic>{'k': hxField(l_q, 'k'), 'x': hxField(l_q, 'x'), 'y': (this.a.h * (0.46 + (hxField(l_q, 'lane') * 0.125))), 't': 0}); }
{ dynamic l_q__1 = l_m;
HxArr.push(this.fly, <String, dynamic>{'k': hxField(l_q__1, 'k'), 'x': hxField(l_q__1, 'x'), 'y': (this.a.h * (0.46 + (hxField(l_q__1, 'lane') * 0.125))), 't': 0}); } }
if ((hxField(l_s, 'id') != hxField(l_m, 'id'))) { { dynamic l_g__2 = 0;
dynamic l_g__3 = this.mob;
while ((l_g__2 < l_g__3.length)) { dynamic l_q__2 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((hxField(l_q__2, 'id') == hxField(l_m, 'id')) && (l_q__2 != l_m))) { (hxPut(l_q__2, 'id', hxField(l_s, 'id'))); } } } }
HxArr.remove(this.mob, l_s);
HxArr.remove(this.mob, l_m);
hxPost(this.pairs, this.pairs = this.pairs + 1);
(this.sel = (-1));
this.a.sound('good', null); } } else { { this.a.sound('miss', 0.7);
(this.sel = l_b); } } }
  void nw_kg_Two(dynamic l_a) { nw_kg_Arcade(l_a); }
}
abstract class kg_Answer {
  dynamic got(dynamic status, dynamic body);
}
class kg_App {
  static dynamic NIGHT = (-15002576);
  static dynamic PURPLE = (-12901272);
  static dynamic GOLD = (-868018);
  static dynamic CREAM = (-1817);
  static dynamic INK = (-14016707);
  static dynamic WHITE = (-1);
  static dynamic GREEN = (-13726889);
  static dynamic RED = (-4179669);
  static dynamic BLUE = (-13865048);
  static dynamic nz(dynamic l_s) { if (((l_s == null) || (l_s == ''))) { return '0'; } else { return l_s; } }
  static dynamic LV = (() { { dynamic l_g = HxStringMap();
l_g.set('easy', 'Easy');
l_g.set('medium', 'Medium');
l_g.set('hard', 'Hard');
l_g.set('ultra', 'Ultra Hard');
return l_g; } })();
  static dynamic PRAISE = <dynamic>['Wonderful!', 'Well done!', 'Brilliant!', 'Great job!', 'Super!', 'Amazing!', 'Glory to God!'];
  dynamic p;
  dynamic w = 400.0;
  dynamic h = 700.0;
  dynamic top = 0.0;
  dynamic bottom = 0.0;
  dynamic def;
  dynamic game;
  dynamic level = 'easy';
  dynamic rtl = false;
  dynamic lg = 'en';
  dynamic spots = <dynamic>[];
  dynamic card;
  dynamic cardT = 0.0;
  dynamic cardY = 0.0;
  dynamic cardMax = 0.0;
  dynamic said = '';
  dynamic sayT = 0.0;
  dynamic now = 0.0;
  dynamic drawn = 0;
  dynamic dirty = true;
  dynamic sayY = 10.0;
  dynamic px = -1.0;
  dynamic py = -1.0;
  dynamic sx = 0.0;
  dynamic sy = 0.0;
  dynamic held = false;
  dynamic inCard = false;
  dynamic moved = false;
  dynamic onSpot = null;
  dynamic timers = <dynamic>[];
  dynamic daily = false;
  dynamic mute = false;
  dynamic waiting = <dynamic>[];
  dynamic ref(dynamic l_s) { if (((this.lg == 'en') || (l_s == null))) { return l_s; }
dynamic l_r = HxEReg('^((?:[1-3] )?[A-Za-z ]+?) (\\d[\\d:,;–-]*)\$', '');
if ((l_r.match(l_s) == true)) { return hxAdd(hxAdd(this.T(l_r.matched(1), null), ' '), l_r.matched(2)); } else { return this.T(l_s, null); } }
  dynamic T(dynamic l_s, [dynamic l_a]) { if ((l_s == null)) { return ''; }
dynamic l_t = ((this.lg == 'en') ? l_s : this.p.tr(l_s));
if ((l_a == null)) { return l_t; } else { return kg_U.fill(l_t, l_a); } }
  dynamic sound(dynamic l_n, [dynamic l_v]) { l_v ??= 1; if (!(this.mute == true)) { this.p.play(l_n, l_v); } }
  dynamic loop(dynamic l_n, dynamic l_v) { this.p.loop(l_n, ((this.mute == true) ? 0 : l_v)); }
  dynamic dataOf = HxStringMap();
  dynamic json(dynamic l_name) { if (!(this.dataOf.exists(l_name) == true)) { { dynamic l_s = this.p.data(l_name);
{ dynamic l_this_ = this.dataOf;
dynamic l_v = (((l_s == null) || (l_s == '')) ? null : HxJsonParser(l_s).doParse());
l_this_.set(l_name, l_v); } } }
return this.dataOf.get(l_name); }
  dynamic best(dynamic l_g, dynamic l_l, dynamic l_score, [dynamic l_low]) { l_low ??= false; dynamic l_k = hxAdd(hxAdd(hxAdd('best.', l_g), '.'), l_l);
dynamic l_o = this.p.get(l_k);
dynamic l_old = (((l_o == null) || (l_o == '')) ? HxMath.NaN : HxStd.parseFloat(l_o));
dynamic l_b = ((HxMath.isNaN(l_old) == true) || (((l_low == true) ? (l_score < l_old) : (l_score > l_old)) == true));
if ((l_b == true)) { this.p.set(l_k, HxStd.string(l_score)); }
return <String, dynamic>{'best': ((l_b == true) ? l_score : l_old), 'fresh': ((l_b == true) && !(HxMath.isNaN(l_old) == true))}; }
  dynamic bestOf(dynamic l_g, dynamic l_l) { dynamic l_o = this.p.get(hxAdd(hxAdd(hxAdd('best.', l_g), '.'), l_l));
if (((l_o == null) || (l_o == ''))) { return HxMath.NaN; } else { return HxStd.parseFloat(l_o); } }
  dynamic award() { dynamic l_m = ((this.level == 'easy') ? 1 : ((this.level == 'medium') ? 2 : 3));
dynamic l_o = HxStd.parseInt(kg_App.nz(this.p.get(hxAdd('trophy.', hxField(this.def, 'id')))));
dynamic l_old = ((l_o == null) ? 0 : l_o);
if ((l_m > l_old)) { { this.p.set(hxAdd('trophy.', hxField(this.def, 'id')), hxAdd('', l_m));
return true; } }
return false; }
  dynamic trophy(dynamic l_g) { dynamic l_o = HxStd.parseInt(kg_App.nz(this.p.get(hxAdd('trophy.', l_g))));
if ((l_o == null)) { return 0; } else { return l_o; } }
  dynamic keep(dynamic l_k, dynamic l_v) { this.p.set(hxAdd('g.', l_k), ((l_v == null) ? '' : HxJsonPrinter.print(l_v, null, null))); }
  dynamic kept(dynamic l_k) { dynamic l_s = this.p.get(hxAdd('g.', l_k));
if ((HxStringTools.endsWith(l_k, '_save') == true)) { (this.loading = hxAdd('g.', l_k)); }
if (((l_s == null) || (l_s == ''))) { return null; }
try { { return HxJsonParser(l_s).doParse(); } } catch (l_g) { { return null; } } }
  dynamic open(dynamic l_id, [dynamic l_lv]) { (this.def = kg_Games.find(l_id));
if ((this.def == null)) { return false; }
if (((l_lv != null) && (l_lv != ''))) { (this.level = l_lv); }
if (((hxField(this.def, 'levels').length > 0) && (HxArr.indexOf(hxField(this.def, 'levels'), this.level, null) < 0))) { (this.level = hxGet(hxField(this.def, 'levels'), 0)); }
if ((hxField(this.def, 'page') == true)) { (this.level = ((l_lv == null) ? '' : l_lv)); } else { this.p.playing(true); }
(this.joining = this.p.call('join', ''));
if ((this.joining == null)) { (this.joining = ''); }
this.start();
return true; }
  dynamic joining = '';
  dynamic start() { if ((this.game != null)) { this.game.leave(); }
this.p.still();
(this.timers = <dynamic>[]);
(this.card = null);
(this.said = '');
(this.spots = <dynamic>[]);
(this.px = (-1));
(this.held = false);
(this.sayY = 10);
try { { (this.game = hxField(this.def, 'make')(this));
(this.game.id = hxField(this.def, 'id'));
this.game.size(this.w, this.h);
this.game.start(); } } catch (l_g) { { dynamic l_e = HxException.caught(l_g);
this.fail(l_e); } }
this.touch(); }
  dynamic loading = '';
  dynamic risk(dynamic l_k) { (this.loading = l_k); }
  dynamic fail(dynamic l_e) { HxLog.trace(hxAdd(hxAdd(hxAdd('game ', hxField(this.def, 'id')), ': '), l_e.details()), <String, dynamic>{'fileName': 'src/kg/App.hx', 'lineNumber': 59, 'className': 'kg.App', 'methodName': 'fail'});
if ((this.loading != '')) { { this.p.set(this.loading, '');
(this.loading = ''); } }
(this.game = (kg_Game()..nw_kg_Game(this)));
this.show('⚠️', hxField(this.def, 'name'), this.T('Something went wrong loading this game. Press New game to try again.', null), <dynamic>[<String, dynamic>{'t': hxAdd('🔄 ', this.T('New game', null)), 'f': this.start, 'main': true}, <String, dynamic>{'t': this.T('All games', null), 'f': this.quit, 'main': false}], null, null); }
  dynamic setLevel(dynamic l_l) { (this.level = l_l);
this.p.set('level', l_l);
this.start(); }
  dynamic quit() { if ((this.game != null)) { this.game.leave(); }
(this.game = null);
this.p.still();
this.p.playing(false);
this.p.exit(); }
  dynamic back() { if (((this.card != null) && (hxField(this.card, 'shut') != null))) { { dynamic l_f = hxField(this.card, 'shut');
(this.card = null);
l_f();
this.touch();
return true; } }
if (((this.game != null) && (this.game.back() == true))) { { this.touch();
return true; } }
if (((((this.card == null) && (this.game != null)) && !(this.game.over == true)) && (this.game.t > 20))) { { this.show('🎮', this.T(hxField(this.def, 'name'), null), this.T('Leave this game?', null), <dynamic>[<String, dynamic>{'t': this.T('Keep playing', null), 'f': this.shut, 'main': true}, <String, dynamic>{'t': this.T('All games', null), 'f': this.quit, 'main': false}], this.shut, null);
return true; } }
this.quit();
return true; }
  dynamic shut() { (this.card = null);
this.touch(); }
  dynamic touch() { (this.dirty = true);
(this.drawn = 0); }
  dynamic after(dynamic l_s, dynamic l_f) { HxArr.push(this.timers, <String, dynamic>{'t': (this.now + l_s), 'f': l_f, 'g': this.game}); }
  dynamic size(dynamic l_W, dynamic l_H, dynamic l_t, dynamic l_b) { (this.w = l_W);
(this.h = l_H);
(this.top = l_t);
(this.bottom = l_b);
if ((this.game != null)) { this.game.size(this.w, this.h); }
this.touch(); }
  dynamic tick(dynamic l_dt) { dynamic l_dt__1 = <dynamic>[l_dt];
dynamic l_gthis = this;
if (((this.joining != '') && (this.card != null))) { { dynamic l_g = 0;
dynamic l_g__1 = hxField(this.card, 'btns');
while ((l_g < l_g__1.length)) { dynamic l_b = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((this.joining != '') && (HxStringTools.startsWith(hxField(l_b, 't'), '🌐') == true))) { { hxField(l_b, 'f')();
break; } } } } }
if ((((this.loading != '') && (this.game != null)) && (this.game.t > 4))) { (this.loading = ''); }
(this.now = (this.now + hxGet(l_dt__1, 0)));
if ((hxGet(l_dt__1, 0) > 0.1)) { (hxSet(l_dt__1, 0, 0.1)); }
dynamic l_go = <dynamic>[this.dirty];
(this.dirty = false);
dynamic l_i = 0;
while ((l_i < this.timers.length)) { if ((hxField(hxGet(this.timers, l_i), 't') <= this.now)) { { dynamic l_x = hxGet(HxArr.splice(this.timers, l_i, 1), 0);
if ((hxField(l_x, 'g') == this.game)) { this.guard(hxField(l_x, 'f')); }
(hxSet(l_go, 0, true)); } } else { (l_i = l_i + 1); } }
if ((this.sayT > 0)) { { (this.sayT = (this.sayT - hxGet(l_dt__1, 0)));
if ((this.sayT <= 0.4)) { (hxSet(l_go, 0, true)); } } }
if (((this.card != null) && (this.cardT < 1))) { { (this.cardT = kg_U.min(1, (this.cardT + (hxGet(l_dt__1, 0) * 5))));
(hxSet(l_go, 0, true)); } }
if ((this.game != null)) { this.guard(() { l_gthis.game.idle(hxGet(l_dt__1, 0)); }); }
if (((this.game != null) && (this.card == null))) { { (this.game.t = (this.game.t + hxGet(l_dt__1, 0)));
this.guard(() { if ((l_gthis.game.step(hxGet(l_dt__1, 0)) == true)) { (hxSet(l_go, 0, true)); } }); } }
if ((this.sparks.length > 0)) { { (hxSet(l_go, 0, true));
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.sparks;
while ((l_g__2 < l_g__3.length)) { dynamic l_s = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
(hxPut(l_s, 't', (hxField(l_s, 't') + hxGet(l_dt__1, 0))));
(hxPut(l_s, 'x', (hxField(l_s, 'x') + (hxField(l_s, 'vx') * hxGet(l_dt__1, 0)))));
(hxPut(l_s, 'y', (hxField(l_s, 'y') + (hxField(l_s, 'vy') * hxGet(l_dt__1, 0)))));
(hxPut(l_s, 'vy', (hxField(l_s, 'vy') + (420 * hxGet(l_dt__1, 0))))); } }
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.sparks;
while ((l_g__5 < l_g__6.length)) { dynamic l_v = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((hxField(l_v, 't') < 2.2)) { HxArr.push(l_g__4, l_v); } } }
(this.sparks = l_g__4); } }
if (!(hxGet(l_go, 0) == true)) { { if ((this.timers.length > 0)) { return false; } else { return false; } } } else { return true; } }
  dynamic guard(dynamic l_f) { try { { l_f(); } } catch (l_g) { { dynamic l_e = HxException.caught(l_g);
this.fail(l_e); } } }
  dynamic sparks = <dynamic>[];
  dynamic confetti() { dynamic l_g = 0;
while ((l_g < 70)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_a = (-1.57079632679489656 + ((HxMath.random() - 0.5) * 1.7));
dynamic l_v = (260 + (HxMath.random() * 360));
HxArr.push(this.sparks, <String, dynamic>{'x': (this.w / 2), 'y': (this.h * 0.45), 'vx': (HxMath.cos(l_a) * l_v), 'vy': (HxMath.sin(l_a) * l_v), 'c': hxGet(<dynamic>[(-868018), (-8695873), (-11553857), (-1543109), (-9715879)], hxMod(l_i, 5)), 't': 0, 'r': (3 + (HxMath.random() * 4))}); } }
  dynamic draw() { dynamic l_gthis = this;
(this.spots = <dynamic>[]);
this.p.save();
if ((this.game != null)) { this.guard(() { l_gthis.p.save();
l_gthis.game.draw(l_gthis.w, l_gthis.h);
l_gthis.p.restore(); }); } else { this.box(0, 0, this.w, this.h, 0, (-15002576)); }
if ((((this.game != null) && (this.card == null)) && (hxField(this.def, 'page') != true))) { this.corner(); }
if ((this.sayT > 0)) { { dynamic l_a = kg_U.min(1, (this.sayT / 0.4));
dynamic l_ww = kg_U.min((this.w - 90), 520);
dynamic l_hh = this.p.para(this.said, 0, 0, (l_ww - 28), 15, (-1), true, 0, false);
this.p.save();
this.p.alpha(l_a);
dynamic l_y = (this.top + this.sayY);
this.box(((this.w / 2) - (l_ww / 2)), l_y, l_ww, (l_hh + 18), 14, (-433447107));
this.p.para(this.said, (((this.w / 2) - (l_ww / 2)) + 14), (l_y + 9), (l_ww - 28), 15, (-1), true, 0, true);
this.p.restore(); } }
if ((this.card != null)) { this.drawCard(); }
{ dynamic l_g = 0;
dynamic l_g__1 = this.sparks;
while ((l_g < l_g__1.length)) { dynamic l_s = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
this.p.save();
this.p.move(hxField(l_s, 'x'), hxField(l_s, 'y'));
this.p.turn(((hxField(l_s, 't') * 6) + hxField(l_s, 'r')));
this.p.alpha(kg_U.min(1, (2.2 - hxField(l_s, 't'))));
this.box((-hxField(l_s, 'r')), ((-hxField(l_s, 'r')) * 0.6), (hxField(l_s, 'r') * 2), (hxField(l_s, 'r') * 1.2), 1, hxField(l_s, 'c'));
this.p.restore(); } }
this.p.restore(); }
  dynamic box(dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh, dynamic l_r, dynamic l_c) { this.p.begin();
this.p.round(l_x, l_y, l_ww, l_hh, l_r);
this.p.fill(l_c, false); }
  dynamic edge(dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh, dynamic l_r, dynamic l_c, dynamic l_lw) { this.p.begin();
this.p.round(l_x, l_y, l_ww, l_hh, l_r);
this.p.stroke(l_c, l_lw); }
  dynamic disc(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_c) { this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.fill(l_c, false); }
  dynamic oval(dynamic l_x, dynamic l_y, dynamic l_rx, dynamic l_ry, dynamic l_c) { this.p.begin();
this.p.arc(l_x, l_y, l_rx, l_ry, 0, 6.283185307179586);
this.p.fill(l_c, false); }
  dynamic ring(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_c, dynamic l_lw) { this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.stroke(l_c, l_lw); }
  dynamic seg(dynamic l_x0, dynamic l_y0, dynamic l_x1, dynamic l_y1, dynamic l_c, dynamic l_lw) { this.p.begin();
this.p.to(l_x0, l_y0);
this.p.line(l_x1, l_y1);
this.p.stroke(l_c, l_lw); }
  dynamic poly(dynamic l_a, dynamic l_c) { this.p.begin();
this.p.to(hxGet(l_a, 0), hxGet(l_a, 1));
dynamic l_i = 2;
while ((l_i < l_a.length)) { this.p.line(hxGet(l_a, l_i), hxGet(l_a, (l_i + 1)));
(l_i = (l_i + 2)); }
this.p.close();
this.p.fill(l_c, false); }
  dynamic shade(dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh, dynamic l_r, dynamic l_c0, dynamic l_c1) { this.p.begin();
this.p.round(l_x, l_y, l_ww, l_hh, l_r);
this.p.grad(false, l_x, l_y, l_x, (l_y + l_hh), <dynamic>[l_c0, l_c1], <dynamic>[0, 1], false); }
  dynamic txt(dynamic l_s, dynamic l_x, dynamic l_y, dynamic l_sz, dynamic l_c, [dynamic l_bold, dynamic l_al, dynamic l_maxW]) { l_bold ??= false; l_al ??= 0; l_maxW ??= 0; if ((l_maxW > 0)) { { dynamic l_ww = this.p.width(l_s, l_sz, l_bold);
if ((l_ww > l_maxW)) { (l_sz = ((l_sz * l_maxW) / l_ww)); } } }
this.p.text(l_s, l_x, l_y, l_sz, l_c, l_bold, l_al, 0, 0); }
  dynamic halo(dynamic l_s, dynamic l_x, dynamic l_y, dynamic l_sz, dynamic l_c, dynamic l_hc, dynamic l_hw, [dynamic l_al]) { l_al ??= 0; this.p.text(l_s, l_x, l_y, l_sz, l_c, true, l_al, l_hc, l_hw); }
  dynamic spot(dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh, dynamic l_f) { HxArr.push(this.spots, <String, dynamic>{'x': l_x, 'y': l_y, 'w': l_ww, 'h': l_hh, 'f': l_f}); }
  dynamic pressed(dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh) { if ((((((((this.held == true) && (this.px >= l_x)) && (this.py >= l_y)) && (this.px < (l_x + l_ww))) && (this.py < (l_y + l_hh))) && (this.onSpot != null)) && (hxField(this.onSpot, 'x') == l_x))) { return (hxField(this.onSpot, 'y') == l_y); } else { return false; } }
  dynamic btn(dynamic l_s, dynamic l_x, dynamic l_y, dynamic l_ww, dynamic l_hh, dynamic l_f, [dynamic l_main, dynamic l_on]) { l_main ??= true; l_on ??= true; dynamic l_d = ((this.pressed(l_x, l_y, l_ww, l_hh) == true) ? 1.5 : 0.0);
if (!(l_on == true)) { { this.p.save();
this.p.alpha(0.45); } }
if ((l_main == true)) { { this.box(l_x, (l_y + 2.5), l_ww, l_hh, kg_U.min(14, (l_hh / 2)), 1073741824);
this.shade(l_x, (l_y + l_d), l_ww, l_hh, kg_U.min(14, (l_hh / 2)), (-10392), (-1331142));
this.txt(l_s, (l_x + (l_ww / 2)), ((l_y + (l_hh / 2)) + l_d), kg_U.min(17, (l_hh * 0.4)), (-14016707), true, 0, (l_ww - 16)); } } else { { this.box(l_x, (l_y + l_d), l_ww, l_hh, kg_U.min(14, (l_hh / 2)), (-922885));
this.edge(l_x, (l_y + l_d), l_ww, l_hh, kg_U.min(14, (l_hh / 2)), (-3293720), 1.4);
this.txt(l_s, (l_x + (l_ww / 2)), ((l_y + (l_hh / 2)) + l_d), kg_U.min(16, (l_hh * 0.4)), (-12901272), true, 0, (l_ww - 16)); } }
if (!(l_on == true)) { this.p.restore(); } else { this.spot(l_x, l_y, l_ww, l_hh, l_f); } }
  dynamic corner() { dynamic l_x = ((this.rtl == true) ? 10.0 : (this.w - 50));
dynamic l_y = (this.top + 8);
this.p.save();
this.p.alpha(0.82);
this.disc((l_x + 20), (l_y + 20), 19, (-1289085123));
{ this.disc(((l_x + 20) + (-8)), (l_y + 20), 2.6, (-1));
this.disc((l_x + 20), (l_y + 20), 2.6, (-1));
this.disc(((l_x + 20) + 8), (l_y + 20), 2.6, (-1)); }
this.p.restore();
HxArr.push(this.spots, <String, dynamic>{'x': (l_x - 4), 'y': (l_y - 6), 'w': 48, 'h': 50, 'f': this.menu}); }
  dynamic cornerRoom() { return 56; }
  dynamic levelName(dynamic l_l) { return this.T(kg_App.LV.get(l_l), null); }
  dynamic menu() { dynamic l_gthis = this;
dynamic l_b = <dynamic>[<String, dynamic>{'t': this.T('Keep playing', null), 'f': this.shut, 'main': true}, <String, dynamic>{'t': hxAdd('🔄 ', this.T('New game', null)), 'f': this.start, 'main': false}];
{ dynamic l_g = 0;
dynamic l_g__1 = this.game.menu();
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
HxArr.push(l_b, <String, dynamic>{'t': hxField(l_m, 't'), 'f': hxField(l_m, 'f'), 'main': false}); } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.def, 'levels');
while ((l_g__2 < l_g__3.length)) { dynamic l_l = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((l_l != this.level)) { { dynamic l_k = l_l;
dynamic l_g__4 = HxStringMap();
l_g__4.set('easy', '🥉 ');
l_g__4.set('medium', '🥈 ');
l_g__4.set('hard', '🥇 ');
l_g__4.set('ultra', '🏆 ');
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(l_g__4.get(l_l), this.levelName(l_l)), 'f': () { l_gthis.setLevel(l_k); }, 'main': false}); } } } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(((this.mute == true) ? '🔇 ' : '🔊 '), this.T('Sounds', null)), 'f': () { (l_gthis.mute = !(l_gthis.mute == true));
l_gthis.p.set('mute', ((l_gthis.mute == true) ? '1' : ''));
if ((l_gthis.mute == true)) { l_gthis.p.still(); }
l_gthis.menu(); }, 'main': false});
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('🎮 ', this.T('All games', null)), 'f': this.quit, 'main': false});
dynamic l_s = this.game.info();
dynamic l_hp = this.game.help();
this.show(hxField(this.def, 'icon'), hxAdd(this.T(hxField(this.def, 'name'), null), ((hxField(this.def, 'levels').length > 0) ? hxAdd(' · ', this.levelName(this.level)) : '')), hxAdd(((l_s == '') ? '' : hxAdd(l_s, '\n')), l_hp), l_b, this.shut, null); }
  dynamic show(dynamic l_icon, dynamic l_title, dynamic l_text, dynamic l_btns, [dynamic l_shut, dynamic l_extra]) { (this.card = <String, dynamic>{'icon': l_icon, 'title': l_title, 'text': l_text, 'btns': l_btns, 'shut': l_shut, 'extra': l_extra});
(this.cardT = 0);
(this.cardY = 0);
this.touch(); }
  dynamic say(dynamic l_s, [dynamic l_sec]) { l_sec ??= 3; (this.said = l_s);
(this.sayT = l_sec);
this.touch(); }
  dynamic drawCard() { dynamic l_c = this.card;
dynamic l_ww = kg_U.min((this.w - 28), 460);
dynamic l_pad = 20.0;
dynamic l_iw = (l_ww - (l_pad * 2));
(this.spots = <dynamic>[]);
this.box(0, 0, this.w, this.h, 0, kg_U.al((-15857632), (0.6 * this.cardT)));
dynamic l_hi = ((hxField(l_c, 'icon') == '') ? 0.0 : 50.0);
dynamic l_ht = this.p.para(hxField(l_c, 'title'), 0, 0, l_iw, 21, (-14016707), true, 0, false);
dynamic l_hx = ((hxField(l_c, 'text') == '') ? 0.0 : (this.p.para(hxField(l_c, 'text'), 0, 0, l_iw, 16, (-14016707), false, 0, false) + 12));
dynamic l_he = ((hxField(l_c, 'extra') == null) ? 0.0 : (hxField(hxField(l_c, 'extra'), 'h') + 12));
dynamic l_two = (hxField(l_c, 'btns').length > 4);
dynamic l_rows = ((l_two == true) ? (HxMath.ceil(((hxField(l_c, 'btns').length - 1) / 2)) + 1) : hxField(l_c, 'btns').length);
dynamic l_hb = (l_rows * 54.0);
dynamic l_all = (((((((l_pad + l_hi) + l_ht) + 10) + l_hx) + l_he) + l_hb) + 8);
dynamic l_room = (((this.h - this.top) - this.bottom) - 24);
dynamic l_hh = kg_U.min(l_all, l_room);
(this.cardMax = (l_all - l_hh));
(this.cardY = kg_U.clamp(this.cardY, 0, this.cardMax));
dynamic l_x = ((this.w - l_ww) / 2);
dynamic l_y = (((this.top + 12) + ((l_room - l_hh) / 2)) + ((1 - this.cardT) * 30));
this.box(l_x, (l_y + 6), l_ww, l_hh, 22, 1426063360);
this.box(l_x, l_y, l_ww, l_hh, 22, (-1817));
this.edge(l_x, l_y, l_ww, l_hh, 22, (-868018), 2);
this.p.save();
this.p.begin();
this.p.round(l_x, l_y, l_ww, l_hh, 22);
this.p.clip(false);
dynamic l_yy = ((l_y + l_pad) - this.cardY);
if ((l_hi > 0)) { { this.txt(hxField(l_c, 'icon'), (this.w / 2), (l_yy + 18), 36, (-14016707), null, null, null);
(l_yy = (l_yy + l_hi)); } }
this.p.para(hxField(l_c, 'title'), (l_x + l_pad), l_yy, l_iw, 21, (-14016707), true, 0, true);
(l_yy = (l_yy + (l_ht + 10)));
if ((l_hx > 0)) { { this.p.para(hxField(l_c, 'text'), (l_x + l_pad), l_yy, l_iw, 16, (-11911332), false, 0, true);
(l_yy = (l_yy + l_hx)); } }
if ((hxField(l_c, 'extra') != null)) { { hxField(hxField(l_c, 'extra'), 'd')((l_x + l_pad), l_yy, l_iw);
(l_yy = (l_yy + l_he)); } }
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_c, 'btns').length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_b = hxGet(hxField(l_c, 'btns'), l_i);
dynamic l_half = ((l_two == true) && (l_i > 0));
dynamic l_k = (l_i - 1);
dynamic l_bw = ((l_half == true) ? ((l_iw - 10) / 2) : l_iw);
dynamic l_bx = ((l_x + l_pad) + (((l_half == true) && ((hxMod(l_k, 2) == 1) != this.rtl)) ? (l_bw + 10) : 0));
dynamic l_by = ((l_half == true) ? ((l_yy + 54) + (hxInt((l_k / 2)) * 54)) : (l_yy + (l_i * 54.0)));
this.btn(hxField(l_b, 't'), l_bx, l_by, l_bw, 46, hxField(l_b, 'f'), hxField(l_b, 'main'), null); } }
this.p.restore();
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.spots;
while ((l_g__2 < l_g__3.length)) { dynamic l_s = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_a = hxField(l_s, 'y');
dynamic l_b__1 = (hxField(l_s, 'y') + hxField(l_s, 'h'));
(hxPut(l_s, 'y', kg_U.max(l_a, l_y)));
(hxPut(l_s, 'h', (kg_U.min(l_b__1, (l_y + l_hh)) - hxField(l_s, 'y')))); } }
if ((hxField(l_c, 'shut') != null)) { HxArr.unshift(this.spots, <String, dynamic>{'x': (-1), 'y': (-1), 'w': 0, 'h': 0, 'f': () {  }}); } }
  dynamic won(dynamic l_text, [dynamic l_trophyToo, dynamic l_extra]) { l_trophyToo ??= true; dynamic l_gthis = this;
if ((this.game != null)) { (this.game.over = true); }
this.p.still();
this.sound('success', null);
dynamic l_nw = ((l_trophyToo == true) && (this.award() == true));
this.confetti();
dynamic l_g = HxStringMap();
l_g.set('easy', '🥉');
l_g.set('medium', '🥈');
l_g.set('hard', '🥇');
l_g.set('ultra', '🏆');
dynamic l_m = l_g.get(this.level);
this.after(0.9, () { l_gthis.show(((l_trophyToo == true) ? l_m : '⭐'), l_gthis.T(kg_U.pick(kg_App.PRAISE), null), hxAdd(l_text, ((l_nw == true) ? hxAdd('\n', l_gthis.T('You earned a new trophy!', null)) : '')), <dynamic>[<String, dynamic>{'t': l_gthis.T('Play again', null), 'f': l_gthis.start, 'main': true}, <String, dynamic>{'t': hxAdd('🎮 ', l_gthis.T('All games', null)), 'f': l_gthis.quit, 'main': false}], null, l_extra); }); }
  dynamic lost(dynamic l_text, [dynamic l_icon, dynamic l_title]) { l_icon ??= '🕊️'; l_title ??= 'Good try!'; dynamic l_gthis = this;
if ((this.game != null)) { (this.game.over = true); }
this.p.still();
this.sound('sad', null);
this.after(0.9, () { l_gthis.show(l_icon, l_gthis.T(l_title, null), l_text, <dynamic>[<String, dynamic>{'t': l_gthis.T('Try again', null), 'f': l_gthis.start, 'main': true}, <String, dynamic>{'t': hxAdd('🎮 ', l_gthis.T('All games', null)), 'f': l_gthis.quit, 'main': false}], null, null); }); }
  dynamic ask(dynamic l_title, dynamic l_opts, [dynamic l_text, dynamic l_icon]) { l_text ??= ''; l_icon ??= ''; dynamic l_gthis = this;
dynamic l_b = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = l_opts.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_o = hxGet(l_opts, l_i);
HxArr.push(l_b, <String, dynamic>{'t': hxField(l_o, 't'), 'f': () { (l_gthis.card = null);
l_gthis.touch();
hxField(l_o, 'f')(); }, 'main': (l_i == 0)}); } }
this.show(((l_icon == '') ? hxField(this.def, 'icon') : l_icon), l_title, l_text, l_b, this.quit, null); }
  dynamic down(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
(this.px = (this.sx = l_x));
(this.py = (this.sy = l_y));
(this.held = true);
(this.moved = false);
(this.onSpot = null);
(this.inCard = (this.card != null));
this.touch();
dynamic l_i = (this.spots.length - 1);
while ((l_i >= 0)) { dynamic l_s = hxGet(this.spots, l_i);
if (((((l_x >= hxField(l_s, 'x')) && (l_y >= hxField(l_s, 'y'))) && (l_x < (hxField(l_s, 'x') + hxField(l_s, 'w')))) && (l_y < (hxField(l_s, 'y') + hxField(l_s, 'h'))))) { { (this.onSpot = l_s);
break; } }
(l_i = l_i - 1); }
if ((((this.onSpot == null) && (this.card == null)) && (this.game != null))) { this.guard(() { l_gthis.game.down(l_x, l_y); }); } }
  dynamic move(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if (!(this.held == true)) { return null; }
if ((kg_U.hyp((l_x - this.sx), (l_y - this.sy)) > 12)) { (this.moved = true); }
if ((this.inCard == true)) { { if (((this.moved == true) && (this.cardMax > 0))) { { (this.cardY = kg_U.clamp((this.cardY - (l_y - this.py)), 0, this.cardMax));
(this.onSpot = null); } } } } else { if ((this.onSpot != null)) { { if (((this.moved == true) && (this.game != null))) { { dynamic l_ox = this.sx;
dynamic l_oy = this.sy;
if ((kg_U.hyp((l_x - this.sx), (l_y - this.sy)) > ((this.game.grabs() == true) ? 10 : 22))) { { (this.onSpot = null);
if ((this.game.grabs() == true)) { this.guard(() { l_gthis.game.down(l_x, l_y); }); } } } } } } } else { if (((this.card == null) && (this.game != null))) { this.guard(() { l_gthis.game.move(l_x, l_y); }); } } }
(this.px = l_x);
(this.py = l_y);
this.touch(); }
  dynamic up(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if (!(this.held == true)) { return null; }
(this.held = false);
this.touch();
dynamic l_s = this.onSpot;
(this.onSpot = null);
if ((l_s != null)) { { this.guard(hxField(l_s, 'f'));
return null; } }
if (((!(this.inCard == true) && (this.card == null)) && (this.game != null))) { this.guard(() { l_gthis.game.up(l_x, l_y); }); } }
  dynamic pinch(dynamic l_f, dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if (((this.card != null) || (this.game == null))) { return null; }
(this.held = false);
(this.onSpot = null);
this.guard(() { l_gthis.game.zoom(l_f, l_x, l_y); });
this.touch(); }
  dynamic wants(dynamic l_x, dynamic l_y) { if (((this.card == null) && (this.game != null))) { return this.game.wheelZoom(l_x, l_y); } else { return false; } }
  dynamic wheel(dynamic l_d) { dynamic l_gthis = this;
if ((this.card != null)) { { (this.cardY = kg_U.clamp((this.cardY + l_d), 0, this.cardMax));
this.touch(); } } else { if ((this.game != null)) { { this.guard(() { l_gthis.game.key(((l_d > 0) ? 'wheeldown' : 'wheelup')); });
this.touch(); } } } }
  dynamic key(dynamic l_k) { dynamic l_gthis = this;
this.touch();
if ((this.card != null)) { { if (((l_k == 'Enter') && (hxField(this.card, 'btns').length > 0))) { { hxField(hxGet(hxField(this.card, 'btns'), 0), 'f')();
return true; } }
return false; } }
dynamic l_r = <dynamic>[false];
if ((this.game != null)) { this.guard(() { (hxSet(l_r, 0, l_gthis.game.key(l_k))); }); }
return hxGet(l_r, 0); }
  dynamic type(dynamic l_title, dynamic l_was, dynamic l_max, dynamic l_done, [dynamic l_multi]) { l_multi ??= false; dynamic l_gthis = this;
this.p.write(l_title, l_was, l_max, l_multi, (kg_Wrote()..nw_kg_Wrote((dynamic l_s) { l_gthis.touch();
l_gthis.guard(() { l_done(((l_multi == true) ? l_s : HxStringTools.trim(l_s))); });
l_gthis.touch(); }))); }
  void nw_kg_App(dynamic l_p) { (this.p = l_p);
(this.lg = l_p.lang());
(this.rtl = (((this.lg == 'ar') || (this.lg == 'ur')) || (this.lg == 'fa')));
dynamic l_l = l_p.get('level');
if (((l_l != null) && (l_l != ''))) { (this.level = l_l); }
(this.mute = (l_p.get('mute') == '1')); }
}
class kg_Stage extends kg_Arcade {
  dynamic home = true;
  dynamic sy = 0.0;
  dynamic smax = 0.0;
  dynamic vy = 0.0;
  dynamic lastY = 0.0;
  dynamic grab = false;
  dynamic top0 = '';
  dynamic hx = <dynamic>[];
  dynamic cells() { return <dynamic>[]; }
  dynamic lead() { return ''; }
  dynamic title() { return this.a.T(hxField(this.a.def, 'name'), null); }
  dynamic goHome() { (this.home = true);
(this.run = false);
(this.over = false);
this.a.shut();
this.p.still();
this.a.touch(); }
  dynamic back() { if ((this.home == true)) { return false; }
this.goHome();
return true; }
  dynamic step(dynamic l_dt) { if (!(this.home == true)) { return this.play(l_dt); }
if (((HxMath.abs(this.vy) > 4) && !(this.grab == true))) { { (this.sy = kg_U.clamp((this.sy - (this.vy * l_dt)), 0, this.smax));
(this.vy = (this.vy * HxMath.exp(((-4) * l_dt))));
return true; } }
return false; }
  dynamic play(dynamic l_dt) { return true; }
  dynamic stars(dynamic l_n, dynamic l_x, dynamic l_y, dynamic l_s) { this.a.txt('★', (l_x + ((((-1) * l_s) * 1.02) * ((this.a.rtl == true) ? (-1) : 1))), l_y, l_s, ((0 < l_n) ? (-875234) : (-2501916)), true, null, null);
this.a.txt('★', (l_x + (((0 * l_s) * 1.02) * ((this.a.rtl == true) ? (-1) : 1))), l_y, l_s, ((1 < l_n) ? (-875234) : (-2501916)), true, null, null);
this.a.txt('★', (l_x + ((l_s * 1.02) * ((this.a.rtl == true) ? (-1) : 1))), l_y, l_s, ((2 < l_n) ? (-875234) : (-2501916)), true, null, null); }
  dynamic starCard(dynamic l_n) { dynamic l_gthis = this;
return <String, dynamic>{'h': 40, 'd': (dynamic l_x, dynamic l_y, dynamic l_w) { l_gthis.stars(l_n, (l_x + (l_w / 2)), (l_y + 20), 34); }}; }
  dynamic drawHome(dynamic l_w, dynamic l_h) { this.a.box(0, 0, l_w, l_h, 0, (-725249));
this.p.begin();
this.p.round(0, 0, l_w, l_h, 0);
this.p.grad(false, 0, 0, 0, l_h, <dynamic>[(-527873), (-2333)], <dynamic>[0, 1], false);
dynamic l_cw = kg_U.min((l_w - 24), 980);
dynamic l_x0 = ((l_w - l_cw) / 2);
dynamic l_y = ((this.a.top + 16) - this.sy);
dynamic l_n = ((l_cw < 420) ? 2 : ((l_cw < 700) ? 3 : 4));
dynamic l_g = 12.0;
dynamic l_c = ((l_cw - (l_g * (l_n - 1))) / l_n);
dynamic l_ph = (l_c * 0.5625);
dynamic l_ch = (l_ph + 56);
dynamic l_bt = ((this.a.rtl == true) ? (l_x0 + 56) : l_x0);
dynamic l_tw = (l_cw - 112);
(l_y = (l_y + (this.p.para(this.title(), (l_x0 + 56), (l_y + 4), l_tw, 22, (-12901272), true, 0, true) + 10)));
(l_y = (l_y + (this.p.para(this.lead(), (l_x0 + 10), l_y, (l_cw - 20), 15, (-11911332), false, 0, true) + 12)));
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.hx;
while ((l_g__1 < l_g__2.length)) { dynamic l_b = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
this.a.btn(hxField(l_b, 't'), ((l_w / 2) - (kg_U.min(l_cw, 340) / 2)), l_y, kg_U.min(l_cw, 340), 44, hxField(l_b, 'f'), false, null);
(l_y = (l_y + 56)); } }
dynamic l_col = 0;
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.cells();
while ((l_g__3 < l_g__4.length)) { dynamic l_q = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_q, 'head') != null)) { { if ((l_col > 0)) { { (l_col = 0);
(l_y = (l_y + (l_ch + l_g))); } }
(l_y = (l_y + 8));
this.a.txt(hxField(l_q, 'head'), ((this.a.rtl == true) ? (l_x0 + l_cw) : l_x0), (l_y + 12), 18, (-12901272), true, ((this.a.rtl == true) ? 1 : (-1)), null);
(l_y = (l_y + 32)); } }
dynamic l_x = (l_x0 + (((this.a.rtl == true) ? ((l_n - 1) - l_col) : l_col) * (l_c + l_g)));
if (((l_y < l_h) && ((l_y + l_ch) > 0))) { { dynamic l_on = this.a.pressed(l_x, l_y, l_c, l_ch);
this.a.box(l_x, (l_y + 3), l_c, l_ch, 14, 570425344);
this.a.box(l_x, l_y, l_c, l_ch, 14, ((l_on == true) ? (-3896) : (-1)));
this.p.save();
this.p.begin();
this.p.round(l_x, l_y, l_c, l_ph, 14);
this.p.clip(false);
if ((hxField(l_q, 'lock') == true)) { this.p.alpha(0.45); }
hxField(l_q, 'pic')(l_x, l_y, l_c, l_ph);
this.p.restore();
this.a.edge(l_x, l_y, l_c, l_ch, 14, (-2504462), 1.5);
this.a.txt(hxField(l_q, 'name'), (l_x + (l_c / 2)), ((l_y + l_ph) + 14), 15, (-14016707), true, 0, (l_c - 10));
if ((hxField(l_q, 'lock') == true)) { this.a.txt('🔒', (l_x + (l_c / 2)), ((l_y + l_ph) + 40), 15, (-14016707), null, null, null); } else { this.stars(hxField(l_q, 'stars'), (l_x + (l_c / 2)), ((l_y + l_ph) + 41), 15); }
if ((hxField(l_q, 'sub') != '')) { this.a.txt(hxField(l_q, 'sub'), (l_x + (l_c / 2)), ((l_y + l_ph) + 28), 10.5, (-8754032), false, 0, (l_c - 8)); }
if (((hxField(l_q, 'mark') != null) && !(hxField(l_q, 'lock') == true))) { this.a.txt(hxField(l_q, 'mark'), ((this.a.rtl == true) ? (l_x + 18) : ((l_x + l_c) - 18)), ((l_y + l_ph) + 41), 13, (-8754032), null, null, null); }
if (!(hxField(l_q, 'lock') == true)) { this.a.spot(l_x, l_y, l_c, l_ch, hxField(l_q, 'f')); } } }
if (((l_col = l_col + 1) == l_n)) { { (l_col = 0);
(l_y = (l_y + (l_ch + l_g))); } } } }
if ((l_col > 0)) { (l_y = (l_y + (l_ch + l_g))); }
(this.smax = kg_U.max(0, ((((l_y + this.sy) + this.a.bottom) + 12) - l_h)));
(this.sy = kg_U.clamp(this.sy, 0, this.smax));
if ((this.smax > 0)) { this.a.box(((this.a.rtl == true) ? 3 : (l_w - 6)), ((this.a.top + 8) + ((((l_h - this.a.top) - 60) * this.sy) / this.smax)), 3, 44, 1.5, 1434144703); } }
  dynamic draw(dynamic l_w, dynamic l_h) { if ((this.home == true)) { this.drawHome(l_w, l_h); } else { this.view(l_w, l_h); } }
  dynamic view(dynamic l_w, dynamic l_h) {  }
  dynamic grabs() { return this.home; }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.home == true)) { { (this.grab = true);
(this.lastY = l_y);
(this.vy = 0); } } else { this.press(l_x, l_y); } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.home == true)) { { if (!(this.grab == true)) { { (this.grab = true);
(this.lastY = l_y); } }
dynamic l_d = (l_y - this.lastY);
(this.sy = kg_U.clamp((this.sy - l_d), 0, this.smax));
(this.vy = ((this.vy * 0.6) + ((l_d * 60) * 0.4)));
(this.lastY = l_y); } } else { this.drag(l_x, l_y); } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.home == true)) { (this.grab = false); } else { this.release(l_x, l_y); } }
  dynamic press(dynamic l_x, dynamic l_y) {  }
  dynamic drag(dynamic l_x, dynamic l_y) {  }
  dynamic release(dynamic l_x, dynamic l_y) {  }
  dynamic key(dynamic l_k) { if (!(this.home == true)) { return false; }
if (((l_k == 'wheeldown') || (l_k == 'ArrowDown'))) { (this.sy = kg_U.clamp((this.sy + 60), 0, this.smax)); } else { if (((l_k == 'wheelup') || (l_k == 'ArrowUp'))) { (this.sy = kg_U.clamp((this.sy - 60), 0, this.smax)); } else { return false; } }
return true; }
  dynamic prize(dynamic l_c, dynamic l_all, dynamic l_c3) { dynamic l_m = ((l_c3 >= l_all) ? 3 : ((l_c >= l_all) ? 2 : ((l_c >= 3) ? 1 : 0)));
if ((l_m <= this.a.trophy(hxField(this.a.def, 'id')))) { return false; }
this.p.set(hxAdd('trophy.', hxField(this.a.def, 'id')), hxAdd('', l_m));
return true; }
  void nw_kg_Stage(dynamic l_a) { nw_kg_Arcade(l_a); }
}
class kg_Doc extends kg_Stage {
  static dynamic two(dynamic l_n) { if ((l_n < 10)) { return hxAdd('0', l_n); } else { return hxAdd('', l_n); } }
  static dynamic iso(dynamic l_d) { dynamic l_tmp = hxAdd(l_d.getFullYear(), '-');
dynamic l_n = (l_d.getMonth() + 1);
dynamic l_n__1 = l_d.getDate();
return hxAdd(hxAdd(hxAdd(l_tmp, ((l_n < 10) ? hxAdd('0', l_n) : hxAdd('', l_n))), '-'), ((l_n__1 < 10) ? hxAdd('0', l_n__1) : hxAdd('', l_n__1))); }
  static dynamic day(dynamic l_s) { dynamic l_q = HxStr.split(l_s, '-');
return HxDate(HxStd.parseInt(hxGet(l_q, 0)), (HxStd.parseInt(hxGet(l_q, 1)) - 1), HxStd.parseInt(hxGet(l_q, 2)), 12, 0, 0); }
  static dynamic add(dynamic l_s, dynamic l_n) { return kg_Doc.iso(HxDate.fromTime((kg_Doc.day(l_s).getTime() + (l_n * 86400000.0)))); }
  dynamic dark = false;
  dynamic fs = 1.0;
  dynamic y = 0.0;
  dynamic x = 0.0;
  dynamic w = 0.0;
  dynamic dry = false;
  dynamic W = 0.0;
  dynamic HH = 0.0;
  dynamic goal = null;
  dynamic ink = (-14016707);
  dynamic dim = (-9805956);
  dynamic paper = (-264208);
  dynamic cardC = (-1);
  dynamic brand = (-10605954);
  dynamic line = (-1845570);
  dynamic soft = (-922885);
  dynamic gold = (-6661606);
  dynamic marks = HxStringMap();
  dynamic wide = 760.0;
  dynamic held2 = false;
  dynamic start() { (this.a.sayY = 10);
(this.dark = (this.p.call('dark', '') == '1'));
dynamic l_f = HxStd.parseFloat(this.p.call('textsize', ''));
(this.fs = ((HxMath.isNaN(l_f) == true) ? 1 : kg_U.clamp(l_f, 0.8, 1.7)));
if ((this.dark == true)) { { (this.ink = (-923172));
(this.dim = (-5002818));
(this.paper = (-15265249));
(this.cardC = (-14476498));
(this.brand = (-2508555));
(this.line = (-12241062));
(this.soft = (-13425078));
(this.gold = (-998552)); } }
(this.home = true);
this.begin(); }
  dynamic begin() {  }
  dynamic build() {  }
  dynamic goHome() {  }
  dynamic back() { return false; }
  dynamic drawHome(dynamic l_ww, dynamic l_h) { (this.W = l_ww);
(this.HH = l_h);
this.a.box(0, 0, l_ww, l_h, 0, this.paper);
(this.w = kg_U.min((l_ww - 28), this.wide));
(this.x = ((l_ww - this.w) / 2));
(this.y = ((this.a.top + 14) - this.sy));
(this.dry = false);
dynamic l_y0 = this.y;
this.build();
(this.smax = kg_U.max(0, ((((this.y + this.sy) + this.a.bottom) + 24) - l_h)));
if (((this.goal != null) && (this.marks.exists(this.goal) == true))) { { (this.sy = kg_U.clamp((this.marks.get(this.goal) - 70), 0, this.smax));
(this.goal = null);
this.a.touch(); } }
(this.sy = kg_U.clamp(this.sy, 0, this.smax));
if ((this.smax > 0)) { this.a.box(((this.a.rtl == true) ? 2 : (l_ww - 5)), ((this.a.top + 4) + (((((l_h - this.a.top) - this.a.bottom) - 60) * this.sy) / this.smax)), 3, 48, 1.5, kg_U.al(this.brand, 0.4)); } }
  dynamic seen(dynamic l_h) { if ((!(this.dry == true) && ((this.y + l_h) > (-40)))) { return (this.y < (this.HH + 40)); } else { return false; } }
  dynamic gap(dynamic l_n) { (this.y = (this.y + l_n)); }
  dynamic mark(dynamic l_k) { if (!(this.dry == true)) { { dynamic l_v = ((this.y + this.sy) - this.a.top);
this.marks.set(l_k, l_v); } } }
  dynamic jump(dynamic l_k) { (this.goal = l_k);
this.a.touch(); }
  dynamic top() { (this.sy = 0);
(this.vy = 0); }
  dynamic say(dynamic l_s, dynamic l_sz, dynamic l_c, [dynamic l_bold, dynamic l_al, dynamic l_after]) { l_bold ??= false; l_al ??= (-1); l_after ??= 8; if (((l_s == '') || (l_s == null))) { return null; }
dynamic l_h = this.p.para(l_s, this.x, this.y, this.w, (l_sz * this.fs), l_c, l_bold, l_al, false);
if ((this.seen(l_h) == true)) { this.p.para(l_s, this.x, this.y, this.w, (l_sz * this.fs), l_c, l_bold, l_al, true); }
(this.y = (this.y + (l_h + l_after))); }
  dynamic h1(dynamic l_s) { this.say(l_s, 25, this.brand, true, (-1), 8); }
  dynamic h2(dynamic l_s) { this.gap(8);
this.say(l_s, 19, this.brand, true, (-1), 6); }
  dynamic h3(dynamic l_s) { this.gap(4);
this.say(l_s, 16.5, this.ink, true, (-1), 5); }
  dynamic words(dynamic l_s) { this.say(l_s, 16, this.ink, null, null, null); }
  dynamic note(dynamic l_s) { this.say(l_s, 13.5, this.dim, null, null, null); }
  dynamic inCard(dynamic l_f, [dynamic l_c, dynamic l_pad, dynamic l_border]) { l_c ??= 0; l_pad ??= 14; l_border ??= 0; dynamic l_x0 = this.x;
dynamic l_w0 = this.w;
dynamic l_y0 = this.y;
dynamic l_d0 = this.dry;
(this.x = (this.x + l_pad));
(this.w = (this.w - (l_pad * 2)));
(this.dry = true);
(this.y = (l_y0 + l_pad));
l_f();
dynamic l_h = (((this.y - l_y0) + l_pad) - 6);
(this.y = l_y0);
(this.dry = l_d0);
if ((this.seen(l_h) == true)) { { this.a.box(l_x0, (l_y0 + 2), l_w0, l_h, 14, 369098752);
this.a.box(l_x0, l_y0, l_w0, l_h, 14, ((l_c == 0) ? this.cardC : l_c));
this.a.edge(l_x0, l_y0, l_w0, l_h, 14, ((l_border == 0) ? this.line : l_border), ((l_border == 0) ? 1 : 2)); } }
if (!(this.dry == true)) { { (this.y = (l_y0 + l_pad));
l_f(); } }
(this.x = l_x0);
(this.w = l_w0);
(this.y = ((l_y0 + l_h) + 12)); }
  dynamic cols(dynamic l_n, dynamic l_each, [dynamic l_g]) { l_g ??= 12; dynamic l_x0 = this.x;
dynamic l_w0 = this.w;
dynamic l_y0 = this.y;
dynamic l_m = this.y;
(this.w = ((l_w0 - (l_g * (l_n - 1))) / l_n));
{ dynamic l_g__1 = 0;
dynamic l_g__2 = l_n;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
(this.y = l_y0);
(this.x = (l_x0 + (((this.a.rtl == true) ? ((l_n - 1) - l_i) : l_i) * (this.w + l_g))));
l_each(l_i);
(l_m = kg_U.max(l_m, this.y)); } }
(this.x = l_x0);
(this.w = l_w0);
(this.y = l_m); }
  dynamic button(dynamic l_s, dynamic l_f, [dynamic l_main, dynamic l_full]) { l_main ??= false; l_full ??= false; dynamic l_h = kg_U.max(44, (24 + (20 * this.fs)));
dynamic l_bw = ((l_full == true) ? this.w : kg_U.min(this.w, (this.p.width(l_s, 16, true) + 44)));
if ((this.seen(l_h) == true)) { this.a.btn(l_s, ((l_full == true) ? this.x : ((this.a.rtl == true) ? ((this.x + this.w) - l_bw) : this.x)), this.y, l_bw, l_h, l_f, l_main, null); }
(this.y = (this.y + (l_h + 10))); }
  dynamic chips(dynamic l_l, [dynamic l_sz, dynamic l_center]) { l_sz ??= 15; l_center ??= false; dynamic l_h = kg_U.max(38, (18 + ((l_sz * 1.3) * this.fs)));
dynamic l_lines = <dynamic>[<dynamic>[]];
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_q = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, kg_U.min(this.w, (this.p.width(hxField(l_q, 't'), (l_sz * this.fs), hxField(l_q, 'on')) + 28))); } }
dynamic l_ws = l_g;
dynamic l_sum = 0.0;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_l.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((l_sum > 0) && ((l_sum + hxGet(l_ws, l_i)) > this.w))) { { HxArr.push(l_lines, <dynamic>[]);
(l_sum = 0); } }
HxArr.push(hxGet(l_lines, (l_lines.length - 1)), l_i);
(l_sum = (l_sum + (hxGet(l_ws, l_i) + 8))); } }
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_lines.length)) { dynamic l_r = hxGet(l_lines, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_tot = -8.0;
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_r.length)) { dynamic l_i__1 = hxGet(l_r, l_g__5);
(l_g__5 = l_g__5 + 1);
(l_tot = (l_tot + (hxGet(l_ws, l_i__1) + 8))); } }
dynamic l_u = ((l_center == true) ? ((this.w - l_tot) / 2) : 0.0);
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_r.length)) { dynamic l_i__2 = hxGet(l_r, l_g__6);
(l_g__6 = l_g__6 + 1);
dynamic l_q__1 = hxGet(l_l, l_i__2);
dynamic l_xx = ((this.a.rtl == true) ? (((this.x + this.w) - l_u) - hxGet(l_ws, l_i__2)) : (this.x + l_u));
if ((this.seen(l_h) == true)) { { dynamic l_on = this.a.pressed(l_xx, this.y, hxGet(l_ws, l_i__2), l_h);
this.a.box(l_xx, this.y, hxGet(l_ws, l_i__2), l_h, (l_h / 2), (() { if ((hxField(l_q__1, 'on') == true)) { { 
return ((this.dark == true) ? (-9551980) : (-10605954)); } } else { return ((l_on == true) ? this.line : this.soft); } })());
this.a.txt(hxField(l_q__1, 't'), (l_xx + (hxGet(l_ws, l_i__2) / 2)), (this.y + (l_h / 2)), (l_sz * this.fs), ((hxField(l_q__1, 'on') == true) ? (-1) : this.ink), hxField(l_q__1, 'on'), 0, (hxGet(l_ws, l_i__2) - 16));
this.a.spot(l_xx, this.y, hxGet(l_ws, l_i__2), l_h, hxField(l_q__1, 'f')); } }
(l_u = (l_u + (hxGet(l_ws, l_i__2) + 8))); } }
(this.y = (this.y + (l_h + 8))); } }
(this.y = (this.y + 4)); }
  dynamic check(dynamic l_s, dynamic l_on, dynamic l_f, [dynamic l_sz]) { l_sz ??= 16; dynamic l_x0 = this.x;
dynamic l_w0 = this.w;
dynamic l_b = 26.0;
(this.w = (this.w - (l_b + 14)));
if (!(this.a.rtl == true)) { (this.x = (this.x + (l_b + 14))); }
dynamic l_h = kg_U.max(36, (this.p.para(l_s, 0, 0, this.w, (l_sz * this.fs), this.ink, false, (-1), false) + 12));
if ((this.seen(l_h) == true)) { { dynamic l_bx = ((this.a.rtl == true) ? ((l_x0 + l_w0) - l_b) : l_x0);
dynamic l_by = ((this.y + (l_h / 2)) - (l_b / 2));
this.a.box(l_bx, l_by, l_b, l_b, 7, ((l_on == true) ? (-13726889) : this.cardC));
this.a.edge(l_bx, l_by, l_b, l_b, 7, ((l_on == true) ? (-13726889) : this.dim), 2);
if ((l_on == true)) { { this.p.begin();
this.p.to((l_bx + 6), (l_by + 14));
this.p.line((l_bx + 11), (l_by + 19));
this.p.line((l_bx + 20), (l_by + 8));
this.p.stroke((-1), 3.2); } }
this.p.para(l_s, this.x, (this.y + 6), this.w, (l_sz * this.fs), ((l_on == true) ? this.dim : this.ink), false, (-1), true);
this.a.spot(l_x0, this.y, l_w0, l_h, l_f); } }
(this.x = l_x0);
(this.w = l_w0);
(this.y = (this.y + (l_h + 4))); }
  dynamic row(dynamic l_s, dynamic l_b, dynamic l_f, [dynamic l_sz]) { l_sz ??= 16; dynamic l_x0 = this.x;
dynamic l_w0 = this.w;
(this.w = (this.w - 52));
if ((this.a.rtl == true)) { (this.x = (this.x + 52)); }
dynamic l_h = kg_U.max(42, (this.p.para(l_s, 0, 0, this.w, (l_sz * this.fs), this.ink, false, (-1), false) + 14));
if ((this.seen(l_h) == true)) { { this.p.para(l_s, this.x, (this.y + 7), this.w, (l_sz * this.fs), this.ink, false, (-1), true);
this.a.btn(l_b, ((this.a.rtl == true) ? l_x0 : ((l_x0 + l_w0) - 42)), ((this.y + (l_h / 2)) - 19), 42, 38, l_f, false, null);
this.a.seg(l_x0, (this.y + l_h), (l_x0 + l_w0), (this.y + l_h), this.line, 1); } }
(this.x = l_x0);
(this.w = l_w0);
(this.y = (this.y + (l_h + 4))); }
  dynamic field(dynamic l_was, dynamic l_hint, dynamic l_max0, dynamic l_multi, dynamic l_f, [dynamic l_title]) { l_title ??= ''; dynamic l_gthis = this;
dynamic l_s = ((l_was == '') ? l_hint : l_was);
dynamic l_h = kg_U.max(((l_multi == true) ? 84 : 46), (this.p.para(l_s, 0, 0, (this.w - 24), (16 * this.fs), this.ink, false, (-1), false) + 24));
if ((this.seen(l_h) == true)) { { this.a.box(this.x, this.y, this.w, l_h, 12, this.cardC);
this.a.edge(this.x, this.y, this.w, l_h, 12, this.brand, 1.6);
this.p.para(l_s, (this.x + 12), (this.y + 12), (this.w - 24), (16 * this.fs), ((l_was == '') ? this.dim : this.ink), false, (-1), true);
this.a.spot(this.x, this.y, this.w, l_h, () { l_gthis.a.type(((l_title == '') ? l_hint : l_title), l_was, l_max0, l_f, l_multi); }); } }
(this.y = (this.y + (l_h + 10))); }
  dynamic pic(dynamic l_name, dynamic l_sx, dynamic l_sy2, dynamic l_sw, dynamic l_sh, [dynamic l_maxW, dynamic l_r]) { l_maxW ??= 9999; l_r ??= 12; dynamic l_ww = kg_U.min(this.w, l_maxW);
dynamic l_h = ((l_ww * l_sh) / l_sw);
dynamic l_xx = (this.x + ((this.w - l_ww) / 2));
if ((this.seen(l_h) == true)) { { this.p.save();
this.p.begin();
this.p.round(l_xx, this.y, l_ww, l_h, l_r);
this.p.clip(false);
this.p.img(l_name, l_sx, l_sy2, l_sw, l_sh, l_xx, this.y, l_ww, l_h);
this.p.restore(); } }
(this.y = (this.y + (l_h + 10))); }
  dynamic rule() { if ((this.seen(2) == true)) { this.a.seg(this.x, (this.y + 4), (this.x + this.w), (this.y + 4), this.line, 1); }
(this.y = (this.y + 14)); }
  dynamic step(dynamic l_dt) { dynamic l_r = super.step(l_dt);
if (!(this.live(l_dt) == true)) { return l_r; } else { return true; } }
  dynamic live(dynamic l_dt) { return false; }
  dynamic key(dynamic l_k) { if ((l_k == 'PageDown')) { { (this.sy = kg_U.clamp((this.sy + (this.HH * 0.85)), 0, this.smax));
return true; } }
if ((l_k == 'PageUp')) { { (this.sy = kg_U.clamp((this.sy - (this.HH * 0.85)), 0, this.smax));
return true; } }
return super.key(l_k); }
  dynamic date(dynamic l_s, [dynamic l_how]) { l_how ??= 'full'; dynamic l_r = this.p.call('date', hxAdd(hxAdd(l_s, '|'), l_how));
if ((l_r == '')) { return l_s; } else { return l_r; } }
  void nw_kg_Doc(dynamic l_a) { nw_kg_Stage(l_a); }
}
class kg_Atlas extends kg_Doc {
  static dynamic K = 27.0;
  static dynamic CX = HxMath.cos(0.610865238198015303);
  static dynamic X(dynamic l_l) { return (600 + (((l_l - 38) * 27.0) * kg_Atlas.CX)); }
  static dynamic Y(dynamic l_l) { return (365 + ((32.5 - l_l) * 27.0)); }
  static dynamic P(dynamic l_c) { return <dynamic>[kg_Atlas.X(hxGet(l_c, 0)), kg_Atlas.Y(hxGet(l_c, 1))]; }
  static dynamic flat(dynamic l_l) { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_c = hxGet(l_l, l_g);
(l_g = l_g + 1);
HxArr.push(l_o, kg_Atlas.X(hxGet(l_c, 0)));
HxArr.push(l_o, kg_Atlas.Y(hxGet(l_c, 1))); } }
return l_o; }
  static dynamic num(dynamic l_o) { return l_o; }
  static dynamic shape(dynamic l_e, dynamic l_y) { dynamic l_l = hxField(l_e, 'shapes');
dynamic l_r = hxGet(hxGet(l_l, 0), 1);
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
if ((kg_Atlas.num(hxGet(l_q, 0)) <= l_y)) { (l_r = hxGet(l_q, 1)); } } }
return l_r; }
  static dynamic parts(dynamic l_e, dynamic l_y) { if ((hxField(l_e, 'parts') != null)) { return hxField(l_e, 'parts'); } else { return <dynamic>[kg_Atlas.shape(l_e, l_y)]; } }
  static dynamic area(dynamic l_l) { dynamic l_t = 0.0;
{ dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_v = hxGet(l_l, l_i);
dynamic l_w = hxGet(l_l, hxMod((l_i + 1), l_l.length));
(l_t = (l_t + ((kg_Atlas.num(hxGet(l_v, 0)) * kg_Atlas.num(hxGet(l_w, 1))) - (kg_Atlas.num(hxGet(l_w, 0)) * kg_Atlas.num(hxGet(l_v, 1)))))); } }
return HxMath.abs((l_t / 2)); }
  static dynamic col(dynamic l_s) { return (HxStd.parseInt(hxAdd('0x', HxStr.substr(l_s, 1, null))) | (-16777216)); }
  static dynamic tone(dynamic l_c, dynamic l_d) { if ((l_d < 0)) { return kg_U.mixC(l_c, (-16777216), ((-l_d) * 1.6)); } else { return kg_U.mixC(l_c, (-1), l_d); } }
  static dynamic inside(dynamic l_x, dynamic l_y, dynamic l_l) { dynamic l_c = false;
dynamic l_j = (l_l.length - 1);
{ dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_xi = kg_Atlas.num(hxGet(hxGet(l_l, l_i), 0));
dynamic l_yi = kg_Atlas.num(hxGet(hxGet(l_l, l_i), 1));
dynamic l_xj = kg_Atlas.num(hxGet(hxGet(l_l, l_j), 0));
dynamic l_yj = kg_Atlas.num(hxGet(hxGet(l_l, l_j), 1));
if ((((l_yi > l_y) != (l_yj > l_y)) && (l_x < ((((l_xj - l_xi) * (l_y - l_yi)) / (l_yj - l_yi)) + l_xi)))) { (l_c = !(l_c == true)); }
(l_j = l_i); } }
return l_c; }
  static dynamic rts(dynamic l_v) { if ((hxField(l_v, 'routes') != null)) { return hxField(l_v, 'routes'); } else { if (((hxField(l_v, 'route') != null) && (hxField(l_v, 'route').length > 1))) { return <dynamic>[hxField(l_v, 'route')]; } else { return <dynamic>[]; } } }
  static dynamic smooth(dynamic l_r) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_r.length)) { dynamic l_c = hxGet(l_r, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, kg_Atlas.P(l_c)); } }
dynamic l_b = l_g;
if ((l_b.length < 3)) { return l_b; }
dynamic l_o = <dynamic>[hxGet(l_b, 0)];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = (l_b.length - 1);
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_p0 = hxGet(l_b, ((l_i > 0) ? (l_i - 1) : 0));
dynamic l_p1 = hxGet(l_b, l_i);
dynamic l_p2 = hxGet(l_b, (l_i + 1));
dynamic l_p3 = hxGet(l_b, (((l_i + 2) < l_b.length) ? (l_i + 2) : (l_i + 1)));
dynamic l_ax = (hxGet(l_p1, 0) + ((hxGet(l_p2, 0) - hxGet(l_p0, 0)) / 6));
dynamic l_ay = (hxGet(l_p1, 1) + ((hxGet(l_p2, 1) - hxGet(l_p0, 1)) / 6));
dynamic l_bx = (hxGet(l_p2, 0) - ((hxGet(l_p3, 0) - hxGet(l_p1, 0)) / 6));
dynamic l_by = (hxGet(l_p2, 1) - ((hxGet(l_p3, 1) - hxGet(l_p1, 1)) / 6));
{ dynamic l_g__4 = 1;
while ((l_g__4 < 13)) { dynamic l_k = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_t = (l_k / 12);
dynamic l_w = (1 - l_t);
HxArr.push(l_o, <dynamic>[((((((l_w * l_w) * l_w) * hxGet(l_p1, 0)) + ((((3 * l_w) * l_w) * l_t) * l_ax)) + ((((3 * l_w) * l_t) * l_t) * l_bx)) + (((l_t * l_t) * l_t) * hxGet(l_p2, 0))), ((((((l_w * l_w) * l_w) * hxGet(l_p1, 1)) + ((((3 * l_w) * l_w) * l_t) * l_ay)) + ((((3 * l_w) * l_t) * l_t) * l_by)) + (((l_t * l_t) * l_t) * hxGet(l_p2, 1)))]); } } } }
return l_o; }
  static dynamic inF(dynamic l_x, dynamic l_y, dynamic l_m) { dynamic l_c = false;
dynamic l_n = hxInt((l_m.length / 2));
dynamic l_j = (l_n - 1);
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_xi = hxGet(l_m, (l_i * 2));
dynamic l_yi = hxGet(l_m, ((l_i * 2) + 1));
dynamic l_xj = hxGet(l_m, (l_j * 2));
dynamic l_yj = hxGet(l_m, ((l_j * 2) + 1));
if ((((l_yi > l_y) != (l_yj > l_y)) && (l_x < ((((l_xj - l_xi) * (l_y - l_yi)) / (l_yj - l_yi)) + l_xi)))) { (l_c = !(l_c == true)); }
(l_j = l_i); } }
return l_c; }
  static dynamic ring(dynamic l_r, dynamic l_k) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = l_k;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <dynamic>[(HxMath.cos((-1.57079632679489656 + ((l_i * 6.283185307179586) / l_k))) * l_r), (HxMath.sin((-1.57079632679489656 + ((l_i * 6.283185307179586) / l_k))) * l_r)]); } }
return l_g; }
  static dynamic DEEP = HxStringMap();
  static dynamic fx(dynamic l_y) { if ((l_y <= 1500)) { return ((l_y / 1500) * 0.325); } else { return (0.325 + (((l_y - 1500) / 525) * 0.675)); } }
  static dynamic kd(dynamic l_q) { dynamic l_l = l_q;
if (((l_l.length > 2) && ((hxGet(l_l, 2) is String) == true))) { return HxStd.string(hxGet(l_l, 2)); } else { return ''; } }
  dynamic D;
  dynamic L;
  dynamic E;
  dynamic V;
  dynamic land = <dynamic>[];
  dynamic lakes = <dynamic>[];
  dynamic rivers = <dynamic>[];
  dynamic reg = HxStringMap();
  dynamic by = HxStringMap();
  dynamic idx = 0;
  dynamic sel = (-1);
  dynamic cam = <String, dynamic>{'x': 600, 'y': 365, 's': 1.4};
  dynamic from0;
  dynamic to1;
  dynamic ft = 1.0;
  dynamic fd = 1.0;
  dynamic mode = 'auto';
  dynamic playing = false;
  dynamic pt = 0.0;
  dynamic speed = 4.2;
  dynamic mw = 1.0;
  dynamic mh = 1.0;
  dynamic side = false;
  dynamic px0 = 0.0;
  dynamic py0 = 0.0;
  dynamic panW = 0.0;
  dynamic deckY = 0.0;
  dynamic la = <String, dynamic>{'s': true, 'r': true, 'n': true, 'm': true, 'b': true};
  dynamic regn = null;
  dynamic old = null;
  dynamic cur = 'atA';
  dynamic oldN = '';
  dynamic fade = 1.0;
  dynamic dirty = true;
  dynamic OV = <dynamic>[];
  dynamic laid = false;
  dynamic shownY = -3000.0;
  dynamic routes = <dynamic>[];
  dynamic rLen = <dynamic>[];
  dynamic rT = 0.0;
  dynamic grabM = 0;
  dynamic mv = false;
  dynamic lx = 0.0;
  dynamic ly = 0.0;
  dynamic fk = 'region';
  dynamic ready = false;
  dynamic lay = 0;
  dynamic u(dynamic l_k, [dynamic l_o]) { dynamic l_s = HxReflect.field(hxField(this.L, 'ui'), l_k);
if ((l_s == null)) { return l_k; }
if ((l_o != null)) { { dynamic l_q = l_o.keys();
while ((hxField(l_q, 'hasNext')() == true)) { dynamic l_q__1 = hxField(l_q, 'next')();
(l_s = HxStringTools.replace(l_s, hxAdd(hxAdd('{', l_q__1), '}'), l_o.get(l_q__1))); } } }
return l_s; }
  dynamic date0(dynamic l_y) { dynamic l_n = hxInt(HxMath.abs(HxMath.round(l_y)));
dynamic l_g = HxStringMap();
l_g.set('y', hxAdd('', l_n));
return this.u(((l_y < 0) ? 'bc' : 'ad'), l_g); }
  dynamic CN(dynamic l_n) { dynamic l_k = HxStringTools.replace(l_n, ' (approx.)', '');
dynamic l_s = HxReflect.field(hxField(this.L, 'city'), l_k);
if ((l_s == null)) { return l_k; } else { return l_s; } }
  dynamic ent(dynamic l_e) { dynamic l_t = HxReflect.field(hxField(this.L, 'ent'), hxAdd(HxStd.string(hxField(l_e, 'name')), ((hxField(l_e, 'modern') == true) ? ' (modern)' : '')));
if ((l_t == null)) { return HxReflect.field(hxField(this.L, 'ent'), hxField(l_e, 'name')); } else { return l_t; } }
  dynamic en(dynamic l_e) { dynamic l_t = this.ent(l_e);
if (((l_t == null) || (hxField(l_t, 'n') == null))) { return hxField(l_e, 'name'); } else { return hxField(l_t, 'n'); } }
  dynamic ed(dynamic l_e) { dynamic l_t = this.ent(l_e);
if (((l_t == null) || (hxField(l_t, 'd') == null))) { return hxField(l_e, 'desc'); } else { return hxField(l_t, 'd'); } }
  dynamic eb(dynamic l_e) { dynamic l_t = this.ent(l_e);
if ((hxField(l_e, 'bible') == null)) { return ''; } else { if (((l_t == null) || (hxField(l_t, 'b') == null))) { return hxField(l_e, 'bible'); } else { return hxField(l_t, 'b'); } } }
  dynamic short(dynamic l_e) { dynamic l_t = this.ent(l_e);
if ((l_t != null)) { { if (((hxField(l_t, 's') != null) && (hxField(l_t, 's') != ''))) { return hxField(l_t, 's'); } else { return this.en(l_e); } } }
return HxStringTools.replace(HxEReg(' Empire| Caliphate| kingdom| \\(traditional\\)| cities|County of |Principality of | \\(.*\\)\$', 'g').replace(hxField(l_e, 'name'), ''), 'Alexander\'s', 'Alexander'); }
  dynamic ev(dynamic l_i, dynamic l_f) { dynamic l_l = hxField(this.L, 'ev');
dynamic l_g = HxStringMap();
l_g.set('title', 't');
l_g.set('desc', 'd');
l_g.set('refs', 'r');
l_g.set('src', 's');
dynamic l_k = l_g.get(l_f);
dynamic l_v = ((l_i < l_l.length) ? HxReflect.field(hxGet(l_l, l_i), l_k) : null);
dynamic l_o = HxReflect.field(hxGet(this.V, l_i), l_f);
if (((l_v != null) && (l_v != ''))) { return l_v; } else { if ((l_o == null)) { return ''; } else { return l_o; } } }
  dynamic span(dynamic l_e) { dynamic l_s = kg_Atlas.num(hxField(l_e, 'start'));
dynamic l_z = kg_Atlas.num(hxField(l_e, 'end'));
dynamic l_a1 = hxInt(HxMath.abs(l_s));
dynamic l_b1 = hxInt(HxMath.abs(l_z));
if ((l_z >= 2025)) { return hxAdd(hxAdd(this.date0(l_s), '–'), this.u('today', null)); } else { if ((l_s >= 0)) { return hxAdd(hxAdd(l_a1, '–'), l_b1); } else { if ((l_z < 0)) { { dynamic l_g = HxStringMap();
l_g.set('y', hxAdd(hxAdd(l_a1, '–'), l_b1));
return this.u('bc', l_g); } } else { return hxAdd(hxAdd(this.date0(l_s), '–'), this.date0(l_z)); } } } }
  dynamic active(dynamic l_y) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.E;
while ((l_g__1 < l_g__2.length)) { dynamic l_e = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((kg_Atlas.num(hxField(l_e, 'start')) <= l_y) && (kg_Atlas.num(hxField(l_e, 'end')) > l_y))) { HxArr.push(l_g, l_e); } } }
return l_g; }
  dynamic start() { super.start();
(this.dark = true);
(this.ink = (-725799));
(this.dim = (-5654853));
(this.paper = (-15853535));
(this.cardC = (-15457488));
(this.brand = (-796254));
(this.line = (-14007982));
(this.soft = (-14731962));
(this.gold = (-1720452)); }
  dynamic begin() { (this.D = HxJsonParser(this.p.data('pages/atlas.json')).doParse());
dynamic l_s = this.p.data(hxAdd(hxAdd('pages/atlas-', this.a.lg), '.json'));
(this.L = HxJsonParser((((l_s == null) || (l_s == '')) ? this.p.data('pages/atlas-en.json') : l_s)).doParse());
(this.E = hxField(this.D, 'entities'));
(this.V = hxField(this.D, 'events'));
{ dynamic l_g = 0;
dynamic l_g__1 = this.E;
while ((l_g < l_g__1.length)) { dynamic l_e = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_v = l_e;
this.by.set(hxField(l_e, 'name'), l_v); } } }
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(this.D, 'land');
while ((l_g__3 < l_g__4.length)) { dynamic l_q = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, kg_Atlas.flat(l_q)); } }
(this.land = l_g__2);
dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
dynamic l_g__7 = hxField(this.D, 'lakes');
while ((l_g__6 < l_g__7.length)) { dynamic l_q__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
HxArr.push(l_g__5, kg_Atlas.flat(l_q__1)); } }
(this.lakes = l_g__5);
dynamic l_g__8 = <dynamic>[];
{ dynamic l_g__9 = 0;
dynamic l_g__10 = hxField(this.D, 'rivers');
while ((l_g__9 < l_g__10.length)) { dynamic l_q__2 = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
HxArr.push(l_g__8, kg_Atlas.flat(l_q__2)); } }
(this.rivers = l_g__8);
{ dynamic l_g__11 = 0;
dynamic l_g__12 = HxReflect.fields(hxField(this.D, 'regions'));
while ((l_g__11 < l_g__12.length)) { dynamic l_k = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
{ dynamic l_this_ = this.reg;
dynamic l_g__13 = <dynamic>[];
{ dynamic l_g__14 = 0;
dynamic l_g__15 = HxReflect.field(hxField(this.D, 'regions'), l_k);
while ((l_g__14 < l_g__15.length)) { dynamic l_q__3 = hxGet(l_g__15, l_g__14);
(l_g__14 = l_g__14 + 1);
HxArr.push(l_g__13, kg_Atlas.flat(l_q__3)); } }
dynamic l_v__1 = l_g__13;
l_this_.set(l_k, l_v__1); } } }
(this.ready = true);
dynamic l_i = HxStd.parseInt(kg_App.nz(this.p.get('atlas.scene')));
this.a.risk('atlas.scene');
(this.idx = ((l_i == null) ? 0 : kg_U.clampI(l_i, 0, (this.V.length - 1))));
this.size(this.a.w, this.a.h); }
  dynamic leave() { { dynamic l_n = 'atA';
this.p.drop(l_n); }
{ dynamic l_n__1 = 'atB';
this.p.drop(l_n__1); }
{ dynamic l_n__2 = 'at0';
this.p.drop(l_n__2); } }
  dynamic size(dynamic l_w, dynamic l_h) { if (!(this.ready == true)) { return null; }
(this.side = ((l_w > l_h) && (l_w > 640)));
if ((this.side == true)) { { (this.panW = kg_U.clamp((l_w * 0.36), 300, 460));
(this.mw = (l_w - this.panW));
(this.mh = (((l_h - this.a.top) - this.a.bottom) - 92));
(this.px0 = ((this.a.rtl == true) ? 0 : this.mw)); } } else { { (this.mw = l_w);
(this.panW = l_w);
(this.mh = kg_U.clamp((((l_h - this.a.top) - this.a.bottom) * 0.5), 200, 560));
(this.px0 = 0); } }
(this.deckY = (this.a.top + this.mh));
(this.py0 = ((this.side == true) ? this.a.top : (this.deckY + 92)));
dynamic l_f = (this.lay == 0);
(this.lay = hxInt(((l_w * 10000) + l_h)));
if ((l_f == true)) { { this.go(this.idx, true);
(this.cam = this.to1);
(this.ft = 1); } } else { if ((this.mode != 'manual')) { this.fly(this.target(), 0); } }
(this.dirty = true);
(this.laid = false); }
  dynamic mx() { if (((this.side == true) && (this.a.rtl == true))) { return this.panW; } else { return 0; } }
  dynamic fitTo(dynamic l_l, dynamic l_pad) { if ((l_l.length == 0)) { return <String, dynamic>{'x': 600, 'y': 365, 's': 1.2}; }
dynamic l_x0 = 1e9;
dynamic l_y0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y1 = -1e9;
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
(l_x0 = kg_U.min(l_x0, hxGet(l_q, 0)));
(l_x1 = kg_U.max(l_x1, hxGet(l_q, 0)));
(l_y0 = kg_U.min(l_y0, hxGet(l_q, 1)));
(l_y1 = kg_U.max(l_y1, hxGet(l_q, 1))); } }
(l_pad = kg_U.min(l_pad, (this.mw * 0.1)));
dynamic l_t = ((l_pad * 0.6) + 44);
dynamic l_r = ((this.mw - l_pad) - 50);
dynamic l_b = ((this.mh - (l_pad * 0.6)) - 22);
dynamic l_s = kg_U.min(3.2, kg_U.max(kg_U.max(((l_x1 - l_x0) / kg_U.max(80, (l_r - l_pad))), ((l_y1 - l_y0) / kg_U.max(60, (l_b - l_t)))), kg_U.max((430 / this.mw), 0.2)));
return <String, dynamic>{'x': (((l_x0 + l_x1) / 2) - ((((l_pad + l_r) / 2) - (this.mw / 2)) * l_s)), 'y': (((l_y0 + l_y1) / 2) - ((((l_t + l_b) / 2) - (this.mh / 2)) * l_s)), 's': l_s}; }
  dynamic target() { dynamic l_v = hxGet(this.V, this.idx);
dynamic l_l = <dynamic>[];
if ((this.mode == 'levant')) { return this.fitTo(<dynamic>[kg_Atlas.P(<dynamic>[33, 37.2]), kg_Atlas.P(<dynamic>[38.8, 29.8])], 40); }
if ((this.mode == 'all')) { return this.fitTo(<dynamic>[kg_Atlas.P(<dynamic>[12, 46]), kg_Atlas.P(<dynamic>[62, 20])], 20); }
{ dynamic l_g = 0;
dynamic l_g__1 = kg_Atlas.rts(l_v);
while ((l_g < l_g__1.length)) { dynamic l_r = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_r;
while ((l_g__2 < l_g__3.length)) { dynamic l_c = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
HxArr.push(l_l, kg_Atlas.P(l_c)); } } } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxField(l_v, 'cities');
while ((l_g__4 < l_g__5.length)) { dynamic l_n = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_c__1 = HxReflect.field(hxField(this.D, 'cities'), l_n);
if ((l_c__1 != null)) { HxArr.push(l_l, kg_Atlas.P(l_c__1)); } } }
if (((l_l.length < 2) || (kg_Atlas.rts(l_v).length == 0))) { { dynamic l_g__6 = 0;
dynamic l_g__7 = this.active(hxField(l_v, 'y'));
while ((l_g__6 < l_g__7.length)) { dynamic l_e = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if (((hxField(l_e, 'ref') == true) && (HxArr.indexOf(hxField(l_v, 'cities'), hxField(l_e, 'city'), null) < 0))) { continue; }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = kg_Atlas.parts(l_e, hxField(l_v, 'y'));
while ((l_g__8 < l_g__9.length)) { dynamic l_q = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
{ dynamic l_g__10 = 0;
dynamic l_g__11 = l_q;
while ((l_g__10 < l_g__11.length)) { dynamic l_c__2 = hxGet(l_g__11, l_g__10);
(l_g__10 = l_g__10 + 1);
HxArr.push(l_l, kg_Atlas.P(l_c__2)); } } } } } } }
return this.fitTo(l_l, 60); }
  dynamic fly(dynamic l_c, dynamic l_sec) { (this.from0 = <String, dynamic>{'x': hxField(this.cam, 'x'), 'y': hxField(this.cam, 'y'), 's': hxField(this.cam, 's')});
(this.to1 = l_c);
(this.fd = l_sec);
(this.ft = 0);
if ((l_sec <= 0)) { { (this.cam = l_c);
(this.ft = 1); } }
(this.laid = false);
(this.dirty = true); }
  dynamic manual() { (this.mode = 'manual');
(this.playing = false);
(this.ft = 1); }
  dynamic go(dynamic l_n, [dynamic l_quick]) { l_quick ??= false; (l_n = kg_U.clampI(l_n, 0, (this.V.length - 1)));
dynamic l_was = this.idx;
(this.idx = l_n);
this.p.set('atlas.scene', hxAdd('', l_n));
dynamic l_v = hxGet(this.V, l_n);
dynamic l_ar = this.active(hxField(l_v, 'y'));
dynamic l_cs = hxField(l_v, 'cities');
if ((((hxField(l_v, 'focus') != null) && (this.by.exists(hxField(l_v, 'focus')) == true)) && (HxArr.indexOf(l_ar, this.by.get(hxField(l_v, 'focus')), null) >= 0))) { (this.sel = hxField(this.by.get(hxField(l_v, 'focus')), 'id')); }
dynamic l_has = false;
{ dynamic l_g = 0;
while ((l_g < l_ar.length)) { dynamic l_e = hxGet(l_ar, l_g);
(l_g = l_g + 1);
if ((hxField(l_e, 'id') == this.sel)) { (l_has = true); } } }
if (!(l_has == true)) { { dynamic l_k = null;
if ((((hxField(l_v, 'clash') != null) && (this.by.exists(hxField(hxField(l_v, 'clash'), 'a')) == true)) && (HxArr.indexOf(l_ar, this.by.get(hxField(hxField(l_v, 'clash'), 'a')), null) >= 0))) { (l_k = this.by.get(hxField(hxField(l_v, 'clash'), 'a'))); }
if ((l_k == null)) { { dynamic l_g__1 = 0;
while ((l_g__1 < l_ar.length)) { dynamic l_e__1 = hxGet(l_ar, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((hxField(l_e__1, 'ref') != true) && (HxArr.indexOf(l_cs, hxField(l_e__1, 'city'), null) >= 0))) { { (l_k = l_e__1);
break; } } } } }
dynamic l_c0 = ((l_cs.length > 0) ? HxReflect.field(hxField(this.D, 'cities'), hxGet(l_cs, 0)) : null);
if (((l_k == null) && (l_c0 != null))) { { dynamic l_bd = 1e9;
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_ar.length)) { dynamic l_e__2 = hxGet(l_ar, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxField(l_e__2, 'ref') != true)) { { dynamic l_g__3 = 0;
dynamic l_g__4 = kg_Atlas.parts(l_e__2, hxField(l_v, 'y'));
while ((l_g__3 < l_g__4.length)) { dynamic l_q = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if (((kg_Atlas.inside(kg_Atlas.num(hxGet(l_c0, 0)), kg_Atlas.num(hxGet(l_c0, 1)), l_q) == true) && (kg_Atlas.area(l_q) < l_bd))) { { (l_bd = kg_Atlas.area(l_q));
(l_k = l_e__2); } } } } } } } } }
if ((l_k == null)) { { dynamic l_g__5 = 0;
while ((l_g__5 < l_ar.length)) { dynamic l_e__3 = hxGet(l_ar, l_g__5);
(l_g__5 = l_g__5 + 1);
if (((hxField(l_e__3, 'ref') != true) && ((l_k == null) || (kg_Atlas.num(hxField(l_e__3, 'start')) > kg_Atlas.num(hxField(l_k, 'start')))))) { (l_k = l_e__3); } } } }
(this.sel = ((l_k == null) ? (-1) : hxField(l_k, 'id'))); } }
dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
dynamic l_g__8 = kg_Atlas.rts(l_v);
while ((l_g__7 < l_g__8.length)) { dynamic l_r = hxGet(l_g__8, l_g__7);
(l_g__7 = l_g__7 + 1);
HxArr.push(l_g__6, kg_Atlas.smooth(l_r)); } }
(this.routes = l_g__6);
dynamic l_g__9 = <dynamic>[];
{ dynamic l_g__10 = 0;
dynamic l_g__11 = this.routes;
while ((l_g__10 < l_g__11.length)) { dynamic l_r__1 = hxGet(l_g__11, l_g__10);
(l_g__10 = l_g__10 + 1);
dynamic l_t = 0.0;
{ dynamic l_g__12 = 1;
dynamic l_g__13 = l_r__1.length;
while ((l_g__12 < l_g__13)) { dynamic l_i = hxPost(l_g__12, l_g__12 = l_g__12 + 1);
(l_t = (l_t + kg_U.hyp((hxGet(hxGet(l_r__1, l_i), 0) - hxGet(hxGet(l_r__1, (l_i - 1)), 0)), (hxGet(hxGet(l_r__1, l_i), 1) - hxGet(hxGet(l_r__1, (l_i - 1)), 1))))); } }
HxArr.push(l_g__9, l_t); } }
(this.rLen = l_g__9);
(this.rT = 0);
if ((this.mode == 'manual')) { (this.mode = 'auto'); }
(this.sy = 0);
this.fly(this.target(), ((l_quick == true) ? 0.35 : kg_U.min(1.3, (this.speed * 0.32))));
(this.oldN = '');
this.build0();
this.marksOf();
(this.pt = 0);
this.a.touch(); }
  dynamic path(dynamic l_l, [dynamic l_closed]) { l_closed ??= true; this.p.begin();
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
if ((l_q.length < 4)) { continue; }
this.p.to(hxGet(l_q, 0), hxGet(l_q, 1));
dynamic l_i = 2;
while ((l_i < l_q.length)) { this.p.line(hxGet(l_q, l_i), hxGet(l_q, (l_i + 1)));
(l_i = (l_i + 2)); }
if ((l_closed == true)) { this.p.close(); } } } }
  dynamic near(dynamic l_l, dynamic l_r) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = l_l;
while ((l_g__1 < l_g__2.length)) { dynamic l_v = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_x0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y0 = 1e9;
dynamic l_y1 = -1e9;
dynamic l_i = 0;
while ((l_i < l_v.length)) { (l_x0 = kg_U.min(l_x0, hxGet(l_v, l_i)));
(l_x1 = kg_U.max(l_x1, hxGet(l_v, l_i)));
(l_y0 = kg_U.min(l_y0, hxGet(l_v, (l_i + 1))));
(l_y1 = kg_U.max(l_y1, hxGet(l_v, (l_i + 1))));
(l_i = (l_i + 2)); }
if (((((l_x0 < (hxGet(l_r, 0) + hxGet(l_r, 2))) && (l_x1 > hxGet(l_r, 0))) && (l_y0 < (hxGet(l_r, 1) + hxGet(l_r, 3)))) && (l_y1 > hxGet(l_r, 1)))) { HxArr.push(l_g, l_v); } } }
return l_g; }
  dynamic soft2(dynamic l_l, dynamic l_modern) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_c = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, kg_Atlas.P(l_c)); } }
dynamic l_b = l_g;
if (((l_modern == true) || (l_b.length < 3))) { { this.p.to(hxGet(hxGet(l_b, 0), 0), hxGet(hxGet(l_b, 0), 1));
{ dynamic l_g__2 = 1;
dynamic l_g__3 = l_b.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
this.p.line(hxGet(hxGet(l_b, l_i), 0), hxGet(hxGet(l_b, l_i), 1)); } }
this.p.close();
return null; } }
if (((l_b.length > 3) && (kg_U.hyp((hxGet(hxGet(l_b, 0), 0) - hxGet(hxGet(l_b, (l_b.length - 1)), 0)), (hxGet(hxGet(l_b, 0), 1) - hxGet(hxGet(l_b, (l_b.length - 1)), 1))) < 0.01))) { HxArr.pop(l_b); }
dynamic l_n = l_b.length;
dynamic l_mx2; l_mx2 = (dynamic l_q, dynamic l_r) { return <dynamic>[(hxGet(l_q, 0) + ((hxGet(l_r, 0) - hxGet(l_q, 0)) * 0.25)), (hxGet(l_q, 1) + ((hxGet(l_r, 1) - hxGet(l_q, 1)) * 0.25))]; };
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_n;
while ((l_g__4 < l_g__5)) { dynamic l_i__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_l2 = l_mx2(hxGet(l_b, l_i__1), hxGet(l_b, hxMod(((l_i__1 + l_n) - 1), l_n)));
dynamic l_r2 = l_mx2(hxGet(l_b, l_i__1), hxGet(l_b, hxMod((l_i__1 + 1), l_n)));
if ((l_i__1 == 0)) { this.p.to(hxGet(l_l2, 0), hxGet(l_l2, 1)); } else { this.p.line(hxGet(l_l2, 0), hxGet(l_l2, 1)); }
this.p.quad(hxGet(hxGet(l_b, l_i__1), 0), hxGet(hxGet(l_b, l_i__1), 1), hxGet(l_r2, 0), hxGet(l_r2, 1)); } }
this.p.close(); }
  dynamic terr(dynamic l_e, dynamic l_y) { this.p.begin();
{ dynamic l_g = 0;
dynamic l_g__1 = kg_Atlas.parts(l_e, l_y);
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
this.soft2(l_q, (hxField(l_e, 'modern') == true)); } } }
  dynamic paint(dynamic l_name, dynamic l_r, dynamic l_k, dynamic l_full) { dynamic l_gthis = this;
this.p.drop(l_name);
this.p.layer(l_name, HxMath.ceil((hxGet(l_r, 2) * l_k)), HxMath.ceil((hxGet(l_r, 3) * l_k)));
this.p.scale(l_k, l_k);
this.p.move((-hxGet(l_r, 0)), (-hxGet(l_r, 1)));
dynamic l_q = (1 / l_k);
dynamic l_l = this.near(this.land, l_r);
dynamic l_lk = this.near(this.lakes, l_r);
this.p.begin();
this.p.round(hxGet(l_r, 0), hxGet(l_r, 1), hxGet(l_r, 2), hxGet(l_r, 3), 0);
this.p.grad(false, 0, hxGet(l_r, 1), (hxGet(l_r, 2) * 0.25), (hxGet(l_r, 1) + hxGet(l_r, 3)), <dynamic>[(-15253677), (-15782594)], <dynamic>[0, 1], false);
this.path(l_l, null);
this.p.stroke(1195344025, (16 * l_q));
this.p.stroke(1381669552, (6 * l_q));
this.p.grad(false, 0, (-300), 0, 1100, <dynamic>[(-4673399), (-3689337), (-3098229)], <dynamic>[0, 0.5, 1], true);
this.p.save();
this.path(l_l, null);
this.p.clip(true);
dynamic l_rg; l_rg = (dynamic l_n, dynamic l_c) { l_gthis.path(l_gthis.near(l_gthis.reg.get(l_n), l_r), null);
l_gthis.p.fill(l_c, true); };
l_rg('north', (-1936218758));
l_rg('desertSoft', 1390727068);
l_rg('desert', (-1930898528));
l_rg('fertSoft', 865052522);
l_rg('fert', (-1938122153));
if ((hxField(this.la, 'm') == true)) { { l_rg('mtn', 947743308);
this.ridges(l_r, l_q); } }
this.p.restore();
this.path(l_lk, null);
this.p.fill((-14857633), false);
this.p.stroke((-11698289), (0.8 * l_q));
if ((l_full == true)) { { dynamic l_v = hxGet(this.V, this.idx);
dynamic l_y = hxField(l_v, 'y');
this.p.save();
this.path(l_l, null);
this.p.clip(true);
dynamic l_ar = this.active(l_y);
HxArr.sort(l_ar, (dynamic l_b, dynamic l_c__1) { dynamic l_d = (((hxField(l_b, 'ref') == true) ? 0 : 1) - ((hxField(l_c__1, 'ref') == true) ? 0 : 1));
if ((l_d != 0)) { return l_d; }
if ((kg_Atlas.area(kg_Atlas.shape(l_b, l_y)) > kg_Atlas.area(kg_Atlas.shape(l_c__1, l_y)))) { return (-1); } else { return 1; } });
{ dynamic l_g = 0;
while ((l_g < l_ar.length)) { dynamic l_e = hxGet(l_ar, l_g);
(l_g = l_g + 1);
dynamic l_c__2 = kg_Atlas.col(hxField(l_e, 'color'));
dynamic l_ref = (hxField(l_e, 'ref') == true);
dynamic l_on = (hxField(l_e, 'id') == this.sel);
this.terr(l_e, l_y);
if (!(l_ref == true)) { this.p.stroke(kg_U.al(kg_Atlas.tone(l_c__2, 0.05), 0.22), (7 * l_q)); }
this.p.fill(kg_U.al(l_c__2, ((l_on == true) ? 0.6 : ((l_ref == true) ? 0.2 : 0.36))), false);
this.p.stroke(kg_U.al(kg_Atlas.tone(l_c__2, -.12), 0.95), (((l_on == true) ? 3 : ((l_ref == true) ? 1 : 1.8)) * l_q));
if (((hxField(l_e, 'modern') == true) && (hxField(l_e, 'name') == 'Palestine'))) { { this.p.save();
this.terr(l_e, l_y);
this.p.clip(false);
this.p.begin();
dynamic l_x = (hxGet(l_r, 0) - hxGet(l_r, 3));
while ((l_x < (hxGet(l_r, 0) + hxGet(l_r, 2)))) { this.p.to(l_x, hxGet(l_r, 1));
this.p.line((l_x + hxGet(l_r, 3)), (hxGet(l_r, 1) + hxGet(l_r, 3)));
(l_x = (l_x + (9 * l_q))); }
this.p.stroke((-1929382961), (1.3 * l_q));
this.p.restore(); } } } }
this.p.restore(); } }
this.path(this.near(this.rivers, l_r), false);
this.p.stroke((-428887866), (1.6 * l_q));
this.path(l_l, null);
this.p.stroke((-1086433708), (0.8 * l_q));
this.p.layerEnd(); }
  dynamic ridges(dynamic l_r, dynamic l_q) { dynamic l_st = (17 * l_q);
{ dynamic l_g = 0;
dynamic l_g__1 = this.near(this.reg.get('mtn'), l_r);
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_x0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y0 = 1e9;
dynamic l_y1 = -1e9;
dynamic l_i = 0;
while ((l_i < l_m.length)) { (l_x0 = kg_U.min(l_x0, hxGet(l_m, l_i)));
(l_x1 = kg_U.max(l_x1, hxGet(l_m, l_i)));
(l_y0 = kg_U.min(l_y0, hxGet(l_m, (l_i + 1))));
(l_y1 = kg_U.max(l_y1, hxGet(l_m, (l_i + 1))));
(l_i = (l_i + 2)); }
(l_x0 = kg_U.max(l_x0, hxGet(l_r, 0)));
(l_x1 = kg_U.min(l_x1, (hxGet(l_r, 0) + hxGet(l_r, 2))));
(l_y0 = kg_U.max(l_y0, hxGet(l_r, 1)));
(l_y1 = kg_U.min(l_y1, (hxGet(l_r, 1) + hxGet(l_r, 3))));
if ((((l_x1 - l_x0) * (l_y1 - l_y0)) > ((l_st * l_st) * 3000))) { continue; }
dynamic l_y = (HxMath.ffloor((l_y0 / l_st)) * l_st);
dynamic l_n = 0;
this.p.begin();
while ((l_y < l_y1)) { dynamic l_x = ((HxMath.ffloor((l_x0 / l_st)) * l_st) + ((hxMod(hxPost(l_n, l_n = l_n + 1), 2) * l_st) / 2));
while ((l_x < l_x1)) { if ((kg_Atlas.inF(l_x, l_y, l_m) == true)) { { this.p.to(l_x, (l_y + (5 * l_q)));
this.p.line((l_x + (3.5 * l_q)), l_y);
this.p.line((l_x + (7 * l_q)), (l_y + (5 * l_q))); } }
(l_x = (l_x + l_st)); }
(l_y = (l_y + (l_st * 0.7))); }
this.p.stroke((-1939977680), (0.9 * l_q)); } } }
  dynamic view0(dynamic l_c, dynamic l_k) { return <dynamic>[(hxField(l_c, 'x') - (((this.mw * hxField(l_c, 's')) * l_k) / 2)), (hxField(l_c, 'y') - (((this.mh * hxField(l_c, 's')) * l_k) / 2)), ((this.mw * hxField(l_c, 's')) * l_k), ((this.mh * hxField(l_c, 's')) * l_k)]; }
  dynamic build0() { if ((this.regn != null)) { { (this.old = this.regn);
(this.oldN = this.cur);
(this.cur = ((this.cur == 'atA') ? 'atB' : 'atA'));
(this.fade = 0); } } else { (this.fade = 1); }
dynamic l_c = ((this.ft < 1) ? this.to1 : this.cam);
(this.regn = this.view0(l_c, 1.3));
this.paint(this.cur, this.regn, (1 / hxField(l_c, 's')), true);
(this.dirty = false); }
  dynamic live(dynamic l_dt) { if ((!(this.ready == true) || (this.lay == 0))) { return false; }
dynamic l_m = false;
if ((this.ft < 1)) { { (this.ft = kg_U.min(1, (this.ft + (l_dt / this.fd))));
dynamic l_e = ((this.ft < 0.5) ? (((4 * this.ft) * this.ft) * this.ft) : (1 - (HxMath.pow((((-2) * this.ft) + 2), 3) / 2)));
(this.cam = <String, dynamic>{'x': (hxField(this.from0, 'x') + ((hxField(this.to1, 'x') - hxField(this.from0, 'x')) * l_e)), 'y': (hxField(this.from0, 'y') + ((hxField(this.to1, 'y') - hxField(this.from0, 'y')) * l_e)), 's': HxMath.exp((HxMath.log(hxField(this.from0, 's')) + ((HxMath.log(hxField(this.to1, 's')) - HxMath.log(hxField(this.from0, 's'))) * l_e)))});
if ((this.ft == 1)) { (this.laid = false); }
(l_m = true); } }
if ((this.fade < 1)) { { (this.fade = kg_U.min(1, (this.fade + (l_dt / 0.8))));
(l_m = true); } }
dynamic l_y = hxField(hxGet(this.V, this.idx), 'y');
if ((HxMath.abs((this.shownY - l_y)) > 0.5)) { { (this.shownY = (this.shownY + ((l_y - this.shownY) * kg_U.min(1, (l_dt * 6)))));
if ((HxMath.abs((this.shownY - l_y)) < 2)) { (this.shownY = l_y); }
(l_m = true); } }
if ((((this.ft >= 1) && (this.grabM == 0)) && (this.dirty == true))) { { (this.regn = null);
dynamic l_f = this.fade;
this.build0();
(this.fade = ((l_f < 1) ? l_f : 1));
(l_m = true); } }
if (((this.ft >= 1) && !(this.laid == true))) { { this.place();
(l_m = true); } }
if ((this.playing == true)) { { (this.pt = (this.pt + l_dt));
if ((this.pt >= this.speed)) { { if ((this.idx >= (this.V.length - 1))) { (this.playing = false); } else { this.go((this.idx + 1), null); } } }
(l_m = true); } }
if (((hxField(this.la, 'r') == true) && (this.routes.length > 0))) { { (this.rT = (this.rT + l_dt));
(l_m = true); } }
if (!(l_m == true)) { { if ((hxField(this.la, 'r') == true)) { return (hxField(hxGet(this.V, this.idx), 'clash') != null); } else { return false; } } } else { return true; } }
  dynamic upc(dynamic l_s) { return HxStr.toUpperCase(l_s); }
  dynamic add2(dynamic l_ax, dynamic l_ay, dynamic l_c, dynamic l_b, dynamic l_pri, dynamic l_must, dynamic l_vis, dynamic l_d) { dynamic l_m = <String, dynamic>{'ax': l_ax, 'ay': l_ay, 'c': l_c, 'b': l_b, 'pri': l_pri, 'must': l_must, 'vis': l_vis, 'd': l_d, 'dx': 0, 'dy': 0, 'on': false, 'lon': false, 'n': this.OV.length};
HxArr.push(this.OV, l_m);
return l_m; }
  dynamic deep(dynamic l_e, dynamic l_y) { dynamic l_ps = kg_Atlas.parts(l_e, l_y);
dynamic l_q = hxGet(l_ps, 0);
{ dynamic l_g = 0;
while ((l_g < l_ps.length)) { dynamic l_z = hxGet(l_ps, l_g);
(l_g = l_g + 1);
if ((kg_Atlas.area(l_z) > kg_Atlas.area(l_q))) { (l_q = l_z); } } }
dynamic l_key = hxAdd(hxAdd(hxAdd(hxAdd(HxStd.string(hxField(l_e, 'id')), ':'), l_q.length), ':'), kg_Atlas.num(hxGet(hxGet(l_q, 0), 0)));
if ((kg_Atlas.DEEP.exists(l_key) == true)) { return kg_Atlas.DEEP.get(l_key); }
dynamic l_x0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y0 = 1e9;
dynamic l_y1 = -1e9;
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_q.length)) { dynamic l_c = hxGet(l_q, l_g__1);
(l_g__1 = l_g__1 + 1);
(l_x0 = kg_U.min(l_x0, hxGet(l_c, 0)));
(l_x1 = kg_U.max(l_x1, hxGet(l_c, 0)));
(l_y0 = kg_U.min(l_y0, hxGet(l_c, 1)));
(l_y1 = kg_U.max(l_y1, hxGet(l_c, 1))); } }
dynamic l_b = null;
dynamic l_bd = -1.0;
{ dynamic l_g__2 = 1;
while ((l_g__2 < 12)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
{ dynamic l_g__3 = 1;
while ((l_g__3 < 12)) { dynamic l_j = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_x = (l_x0 + (((l_x1 - l_x0) * l_i) / 12));
dynamic l_z__1 = (l_y0 + (((l_y1 - l_y0) * l_j) / 12));
if (!(kg_Atlas.inside(l_x, l_z__1, l_q) == true)) { continue; }
dynamic l_d = 1e9;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_q.length;
while ((l_g__4 < l_g__5)) { dynamic l_k = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_A = hxGet(l_q, l_k);
dynamic l_B = hxGet(l_q, hxMod((l_k + 1), l_q.length));
dynamic l_ax = kg_Atlas.num(hxGet(l_A, 0));
dynamic l_ay = kg_Atlas.num(hxGet(l_A, 1));
dynamic l_dx = (kg_Atlas.num(hxGet(l_B, 0)) - l_ax);
dynamic l_dy = (kg_Atlas.num(hxGet(l_B, 1)) - l_ay);
dynamic l_n = ((l_dx * l_dx) + (l_dy * l_dy));
dynamic l_t = kg_U.clamp(((((l_x - l_ax) * l_dx) + ((l_z__1 - l_ay) * l_dy)) / ((l_n == 0) ? 1 : l_n)), 0, 1);
(l_d = kg_U.min(l_d, kg_U.hyp(((l_x - l_ax) - (l_t * l_dx)), ((l_z__1 - l_ay) - (l_t * l_dy))))); } }
if ((l_d > l_bd)) { { (l_bd = l_d);
(l_b = <dynamic>[l_x, l_z__1]); } } } } } }
kg_Atlas.DEEP.set(l_key, l_b);
return l_b; }
  dynamic marksOf() { dynamic l_gthis = this;
(this.OV = <dynamic>[]);
dynamic l_v = hxGet(this.V, this.idx);
dynamic l_y = hxField(l_v, 'y');
dynamic l_ar = this.active(l_y);
dynamic l_cs = hxField(l_v, 'cities');
dynamic l_g = HxStringMap();
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_ar.length)) { dynamic l_e = hxGet(l_ar, l_g__1);
(l_g__1 = l_g__1 + 1);
l_g.set(this.upc(this.short(l_e)), true); } }
dynamic l_names = l_g;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.D, 'geo');
while ((l_g__2 < l_g__3.length)) { dynamic l_g__4 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_s = this.u(hxAdd('geo_', hxGet(l_g__4, 0)), null);
dynamic l_kd = hxGet(l_g__4, 2);
dynamic l_c = kg_Atlas.P(hxGet(l_g__4, 1));
if ((l_names.exists(l_s) == true)) { continue; }
dynamic l_z = ((l_kd == 'land') ? 11.0 : 13.0);
dynamic l_ww = this.p.width(l_s, l_z, (l_kd == 'land'));
this.add2(hxGet(l_c, 0), hxGet(l_c, 1), <dynamic>[<dynamic>[0, 0], <dynamic>[0, (-16)], <dynamic>[0, 16]], <dynamic>[((-l_ww) / 2), (-10), l_ww, 18], 90, false, () { return hxField(l_gthis.la, 'n'); }, (dynamic l_x, dynamic l_yy) { l_gthis.a.txt(l_s, l_x, l_yy, l_z, ((l_kd == 'sea') ? (-1717580837) : ((l_kd == 'fert') ? (-1285916102) : (-1939977680))), (l_kd == 'land'), null, null); }); } }
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_ar.length)) { dynamic l_e__1 = hxGet(l_ar, l_g__5);
(l_g__5 = l_g__5 + 1);
dynamic l_q = this.deep(l_e__1, l_y);
if ((l_q == null)) { continue; }
dynamic l_s__1 = this.upc(this.short(l_e__1));
dynamic l_A = kg_Atlas.area(kg_Atlas.shape(l_e__1, l_y));
dynamic l_z__1 = ((l_A > 40) ? 13.0 : 11.5);
dynamic l_ww__1 = (this.p.width(l_s__1, l_z__1, true) + 4);
dynamic l_c__1 = kg_Atlas.P(l_q);
dynamic l_cc = kg_Atlas.col(hxField(l_e__1, 'color'));
this.add2(hxGet(l_c__1, 0), hxGet(l_c__1, 1), <dynamic>[<dynamic>[0, 0], <dynamic>[0, (-14)], <dynamic>[0, 14], <dynamic>[(-24), 0], <dynamic>[24, 0]], <dynamic>[((-l_ww__1) / 2), (-10), l_ww__1, 19], (60 - kg_U.min(20, (l_A / 10))), false, () { if ((hxField(l_gthis.la, 'n') == true)) { return (((l_A * 597) / (hxField(l_gthis.cam, 's') * hxField(l_gthis.cam, 's'))) > 4000); } else { return false; } }, (dynamic l_x__1, dynamic l_yy__1) { l_gthis.a.halo(l_s__1, l_x__1, l_yy__1, l_z__1, kg_Atlas.tone(l_cc, 0.6), kg_Atlas.tone(l_cc, -.38), 3, null); }); } }
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_cs.length)) { dynamic l_n = hxGet(l_cs, l_g__6);
(l_g__6 = l_g__6 + 1);
dynamic l_c0 = HxReflect.field(hxField(this.D, 'cities'), l_n);
if ((l_c0 == null)) { continue; }
dynamic l_c__2 = kg_Atlas.P(l_c0);
dynamic l_s__2 = this.CN(l_n);
dynamic l_ww__2 = (this.p.width(l_s__2, 12, true) + 4);
this.add2(hxGet(l_c__2, 0), hxGet(l_c__2, 1), <dynamic>[<dynamic>[0, 0]], <dynamic>[(-6), (-6), 12, 12], 10, true, () { return true; }, (dynamic l_x__2, dynamic l_yy__2) { dynamic l_t = (hxMod(l_gthis.a.now, 2) / 2);
l_gthis.a.ring(l_x__2, l_yy__2, (6 + (9 * l_t)), kg_U.al((-6486), (1 - l_t)), 1.2);
l_gthis.a.disc(l_x__2, l_yy__2, 4.2, (-3639));
l_gthis.a.ring(l_x__2, l_yy__2, 4.2, (-14017010), 1.6); });
this.add2(hxGet(l_c__2, 0), hxGet(l_c__2, 1), <dynamic>[<dynamic>[((l_ww__2 / 2) + 8), 0], <dynamic>[(((-l_ww__2) / 2) - 8), 0], <dynamic>[0, (-15)], <dynamic>[0, 17]], <dynamic>[((-l_ww__2) / 2), (-9), l_ww__2, 18], 12, false, () { return hxField(l_gthis.la, 'n'); }, (dynamic l_x__3, dynamic l_yy__3) { l_gthis.a.halo(l_s__2, l_x__3, l_yy__3, 12, (-2340), (-535815130), 3.4, null); }); } }
dynamic l_ord = HxArr.copy(l_ar);
HxArr.sort(l_ord, (dynamic l_b, dynamic l_c__3) { dynamic l_sc; l_sc = (dynamic l_e__2) { return (((((hxField(l_e__2, 'id') == l_gthis.sel) ? 1e6 : 0) + ((HxArr.indexOf(l_cs, hxField(l_e__2, 'city'), null) >= 0) ? 1e5 : 0)) + ((hxField(l_e__2, 'ref') == true) ? 0 : 1e4)) + kg_Atlas.area(kg_Atlas.shape(l_e__2, l_y))); };
if ((l_sc(l_b) > l_sc(l_c__3))) { return (-1); } else { return 1; } });
dynamic l_cand = HxArr.concat(HxArr.concat(HxArr.concat(HxArr.concat(HxArr.concat(<dynamic>[<dynamic>[0.0, 0.0]], kg_Atlas.ring(34, 8)), kg_Atlas.ring(52, 12)), kg_Atlas.ring(74, 16)), kg_Atlas.ring(100, 16)), kg_Atlas.ring(130, 20));
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_ord.length;
while ((l_g__7 < l_g__8)) { dynamic l_i = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_e__3 = hxGet(l_ord, l_i);
dynamic l_id = hxField(l_e__3, 'id');
dynamic l_l = hxField(l_e__3, 'loc');
dynamic l_sh = kg_Atlas.shape(l_e__3, l_y);
if ((l_l == null)) { { dynamic l_sx = 0.0;
dynamic l_sy2 = 0.0;
{ dynamic l_g__9 = 0;
while ((l_g__9 < l_sh.length)) { dynamic l_c__4 = hxGet(l_sh, l_g__9);
(l_g__9 = l_g__9 + 1);
(l_sx = (l_sx + kg_Atlas.num(hxGet(l_c__4, 0))));
(l_sy2 = (l_sy2 + kg_Atlas.num(hxGet(l_c__4, 1)))); } }
(l_l = <dynamic>[(l_sx / l_sh.length), (l_sy2 / l_sh.length)]); } }
dynamic l_c__5 = kg_Atlas.P(l_l);
dynamic l_A__1 = kg_Atlas.area(l_sh);
dynamic l_s__3 = this.short(l_e__3);
dynamic l_ww__3 = (this.p.width(l_s__3, 11, true) + 4);
dynamic l_m = this.add2(hxGet(l_c__5, 0), hxGet(l_c__5, 1), l_cand, <dynamic>[(-19), (-19), 38, 38], ((20 + (l_i * 0.5)) - ((l_id == this.sel) ? 6 : 0)), false, () { if ((hxField(l_gthis.la, 's') == true)) { { if (!((l_id == l_gthis.sel) || (HxArr.indexOf(l_cs, hxField(l_e__3, 'city'), null) >= 0))) { return (((l_A__1 * 597) / (hxField(l_gthis.cam, 's') * hxField(l_gthis.cam, 's'))) > 2600); } else { return true; } } } else { return false; } }, null);
(hxPut(l_m, 'lb', <dynamic>[((-l_ww__3) / 2), 21, l_ww__3, 14]));
(hxPut(l_m, 'f', () { l_gthis.choose(l_e__3); }));
(hxPut(l_m, 'd', (dynamic l_x__4, dynamic l_yy__4) { if ((kg_U.hyp(hxField(l_m, 'dx'), hxField(l_m, 'dy')) > 6)) { { l_gthis.a.seg(l_x__4, l_yy__4, (l_x__4 - hxField(l_m, 'dx')), (l_yy__4 - hxField(l_m, 'dy')), (-856499802), 1);
l_gthis.a.disc((l_x__4 - hxField(l_m, 'dx')), (l_yy__4 - hxField(l_m, 'dy')), 2.6, (-6486)); } }
dynamic l_z__2 = ((l_id == l_gthis.sel) ? 46.0 : 38.0);
if ((l_id == l_gthis.sel)) { l_gthis.a.ring(l_x__4, l_yy__4, ((l_z__2 / 2) + 2), (-6486), 2); }
l_gthis.seal(l_id, (l_x__4 - (l_z__2 / 2)), (l_yy__4 - (l_z__2 / 2)), l_z__2);
if (((hxField(l_m, 'lon') == true) && (hxField(l_gthis.la, 'n') == true))) { l_gthis.a.halo(l_s__3, l_x__4, (l_yy__4 + 28), 11, (-725799), (-535815130), 3, null); } })); } }
if (((hxField(l_v, 'clash') != null) && (this.routes.length > 0))) { this.battle(l_v); } }
  dynamic seal(dynamic l_id, dynamic l_x, dynamic l_yy, dynamic l_z) { this.p.img('seals.png', (hxMod(l_id, 10) * 104), (hxInt((l_id / 10)) * 104), 104, 104, l_x, l_yy, l_z, l_z); }
  dynamic battle(dynamic l_v) { dynamic l_gthis = this;
dynamic l_c = hxField(l_v, 'clash');
dynamic l_l = hxField(l_v, 'route');
dynamic l_q = kg_Atlas.P(((hxField(l_c, 'at') != null) ? hxField(l_c, 'at') : hxGet(l_l, (l_l.length - 1))));
dynamic l_A = this.by.get(hxField(l_c, 'a'));
dynamic l_B = this.by.get(hxField(l_c, 'd'));
dynamic l_an = ((hxField(l_c, 'aname') != null) ? hxField(l_c, 'aname') : ((l_A != null) ? this.short(l_A) : hxField(l_c, 'a')));
dynamic l_dn = ((l_B != null) ? this.short(l_B) : hxField(l_c, 'd'));
dynamic l_bt = HxReflect.field(hxField(this.L, 'battle'), hxField(l_c, 'battle'));
if ((l_bt == null)) { (l_bt = hxField(l_c, 'battle')); }
dynamic l_o = hxField(l_c, 'o');
dynamic l_res;
if ((l_o == 'stalemate')) { (l_res = this.u('stalemate', null)); } else { if ((l_o == 'repulsed')) { { dynamic l_g = HxStringMap();
l_g.set('x', ((hxField(l_c, 'd') == 'Judah') ? this.CN('Jerusalem') : l_dn));
(l_res = this.u('holds', l_g)); } } else { { dynamic l_g__1 = HxStringMap();
l_g__1.set('x', l_an);
(l_res = this.u('prevails', l_g__1)); } } }
dynamic l_t1 = hxAdd(hxAdd(l_bt, ' · '), this.date0(hxField(l_v, 'y')));
dynamic l_t2 = hxAdd(hxAdd(l_an, ((this.a.rtl == true) ? ' ⟵ ' : ' ⟶ ')), l_dn);
dynamic l_ww = kg_U.min((this.mw - 90), (kg_U.max(this.p.width(l_t1, 12, true), kg_U.max(this.p.width(l_t2, 12, false), this.p.width(l_res, 11.5, true))) + 28));
dynamic l_rc = ((l_o == 'stalemate') ? (-6302465) : ((l_o == 'repulsed') ? (-4331354) : (-19350)));
this.add2(hxGet(l_q, 0), hxGet(l_q, 1), <dynamic>[<dynamic>[0, 0]], <dynamic>[(-14), (-14), 28, 28], 1, true, () { return hxField(l_gthis.la, 'r'); }, (dynamic l_x, dynamic l_yy) { dynamic l_t = (hxMod(l_gthis.a.now, 1.6) / 1.6);
l_gthis.a.ring(l_x, l_yy, (12 + (12 * l_t)), kg_U.al((-12389), (1 - l_t)), 1.6);
l_gthis.a.disc(l_x, l_yy, 13, (-14019576));
l_gthis.a.ring(l_x, l_yy, 13, (-12389), 1.6);
l_gthis.a.seg((l_x - 6), (l_yy + 6), (l_x + 6), (l_yy - 6), (-7491), 2);
l_gthis.a.seg((l_x - 6), (l_yy - 6), (l_x + 6), (l_yy + 6), (-7491), 2);
l_gthis.a.seg((l_x - 6), (l_yy + 2), (l_x - 2), (l_yy + 6), (-7491), 2);
l_gthis.a.seg((l_x + 6), (l_yy + 2), (l_x + 2), (l_yy + 6), (-7491), 2); });
this.add2(hxGet(l_q, 0), hxGet(l_q, 1), <dynamic>[<dynamic>[((l_ww / 2) + 20), 0], <dynamic>[(((-l_ww) / 2) - 20), 0], <dynamic>[0, 51], <dynamic>[0, (-51)], <dynamic>[((l_ww / 2) + 20), 41], <dynamic>[(((-l_ww) / 2) - 20), 41]], <dynamic>[((-l_ww) / 2), (-31), l_ww, 62], 2, false, () { return hxField(l_gthis.la, 'r'); }, (dynamic l_x__1, dynamic l_yy__1) { l_gthis.a.box((l_x__1 - (l_ww / 2)), (l_yy__1 - 31), l_ww, 62, 10, (-233824213));
l_gthis.a.edge((l_x__1 - (l_ww / 2)), (l_yy__1 - 31), l_ww, 62, 10, (-1996501093), 1);
l_gthis.a.txt(l_t1, l_x__1, (l_yy__1 - 17), 12, (-10067), true, 0, (l_ww - 16));
l_gthis.a.txt(l_t2, l_x__1, l_yy__1, 12, (-1449004), false, 0, (l_ww - 16));
l_gthis.a.txt(l_res, l_x__1, (l_yy__1 + 18), 11.5, l_rc, true, 0, (l_ww - 16)); }); }
  dynamic place() { dynamic l_gthis = this;
(this.laid = true);
dynamic l_bx = <dynamic>[<dynamic>[0, 0, kg_U.min((this.mw * 0.62), 250), 62], <dynamic>[(this.mw - 54), 0, 54, 222], <dynamic>[0, (this.mh - 22), this.mw, 22]];
dynamic l_l = HxArr.copy(this.OV);
HxArr.sort(l_l, (dynamic l_b, dynamic l_c) { if ((hxField(l_b, 'pri') < hxField(l_c, 'pri'))) { return (-1); } else { if ((hxField(l_b, 'pri') > hxField(l_c, 'pri'))) { return 1; } else { return (hxField(l_b, 'n') - hxField(l_c, 'n')); } } });
dynamic l_hit; l_hit = (dynamic l_b__1) { if (((((hxGet(l_b__1, 0) < 2) || (hxGet(l_b__1, 1) < 2)) || ((hxGet(l_b__1, 0) + hxGet(l_b__1, 2)) > (l_gthis.mw - 2))) || ((hxGet(l_b__1, 1) + hxGet(l_b__1, 3)) > (l_gthis.mh - 2)))) { return true; }
{ dynamic l_g = 0;
while ((l_g < l_bx.length)) { dynamic l_o = hxGet(l_bx, l_g);
(l_g = l_g + 1);
if (((((hxGet(l_b__1, 0) < (hxGet(l_o, 0) + hxGet(l_o, 2))) && (hxGet(l_o, 0) < (hxGet(l_b__1, 0) + hxGet(l_b__1, 2)))) && (hxGet(l_b__1, 1) < (hxGet(l_o, 1) + hxGet(l_o, 3)))) && (hxGet(l_o, 1) < (hxGet(l_b__1, 1) + hxGet(l_b__1, 3))))) { return true; } } }
return false; };
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_m = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_x = (((hxField(l_m, 'ax') - hxField(this.cam, 'x')) / hxField(this.cam, 's')) + (this.mw / 2));
dynamic l_yy = (((hxField(l_m, 'ay') - hxField(this.cam, 'y')) / hxField(this.cam, 's')) + (this.mh / 2));
dynamic l_off = ((((l_x < (-8)) || (l_yy < (-8))) || (l_x > (this.mw + 8))) || (l_yy > (this.mh + 8)));
(hxPut(l_m, 'on', false));
(hxPut(l_m, 'lon', false));
if ((!(hxField(l_m, 'vis')() == true) || ((l_off == true) && !(hxField(l_m, 'must') == true)))) { continue; }
dynamic l_ok = false;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(l_m, 'c');
while ((l_g__2 < l_g__3.length)) { dynamic l_c__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_b__2 = <dynamic>[((l_x + hxGet(l_c__1, 0)) + hxGet(hxField(l_m, 'b'), 0)), ((l_yy + hxGet(l_c__1, 1)) + hxGet(hxField(l_m, 'b'), 1)), hxGet(hxField(l_m, 'b'), 2), hxGet(hxField(l_m, 'b'), 3)];
if (!(l_hit(l_b__2) == true)) { { (l_ok = true);
(hxPut(l_m, 'dx', hxGet(l_c__1, 0)));
(hxPut(l_m, 'dy', hxGet(l_c__1, 1)));
HxArr.push(l_bx, l_b__2);
break; } } } }
if ((!(l_ok == true) && (hxField(l_m, 'must') == true))) { { (l_ok = true);
(hxPut(l_m, 'dx', (hxPut(l_m, 'dy', 0))));
HxArr.push(l_bx, <dynamic>[(l_x + hxGet(hxField(l_m, 'b'), 0)), (l_yy + hxGet(hxField(l_m, 'b'), 1)), hxGet(hxField(l_m, 'b'), 2), hxGet(hxField(l_m, 'b'), 3)]); } }
(hxPut(l_m, 'on', l_ok));
if (((l_ok == true) && (hxField(l_m, 'lb') != null))) { { dynamic l_b__3 = <dynamic>[((l_x + hxField(l_m, 'dx')) + hxGet(hxField(l_m, 'lb'), 0)), ((l_yy + hxField(l_m, 'dy')) + hxGet(hxField(l_m, 'lb'), 1)), hxGet(hxField(l_m, 'lb'), 2), hxGet(hxField(l_m, 'lb'), 3)];
if (!(l_hit(l_b__3) == true)) { { (hxPut(l_m, 'lon', true));
HxArr.push(l_bx, l_b__3); } } } } } } }
  dynamic choose(dynamic l_e) { (this.playing = false);
(this.sel = hxField(l_e, 'id'));
(this.dirty = true);
this.marksOf();
(this.laid = false);
this.jump('detail');
this.a.touch(); }
  dynamic pict(dynamic l_n, dynamic l_r, dynamic l_o) { if (((l_r == null) || (l_o <= 0))) { return null; }
this.p.save();
this.p.alpha(l_o);
this.p.img(l_n, 0, 0, this.p.imgW(l_n), this.p.imgH(l_n), (((hxGet(l_r, 0) - hxField(this.cam, 'x')) / hxField(this.cam, 's')) + (this.mw / 2)), (((hxGet(l_r, 1) - hxField(this.cam, 'y')) / hxField(this.cam, 's')) + (this.mh / 2)), (hxGet(l_r, 2) / hxField(this.cam, 's')), (hxGet(l_r, 3) / hxField(this.cam, 's')));
this.p.restore(); }
  dynamic drawHome(dynamic l_WW, dynamic l_H) { dynamic l_gthis = this;
if ((!(this.ready == true) || (this.lay == 0))) { return null; }
this.a.box(0, 0, l_WW, l_H, 0, this.paper);
dynamic l_X0 = this.mx();
dynamic l_T = this.a.top;
if ((this.p.imgW('at0') == 0)) { this.paint('at0', <dynamic>[(-560), (-270), 2320, 1300], 0.5, false); }
if ((this.regn == null)) { this.build0(); }
this.p.save();
this.p.move(l_X0, l_T);
this.p.begin();
this.p.round(0, 0, this.mw, this.mh, 0);
this.p.clip(false);
this.a.box(0, 0, this.mw, this.mh, 0, (-15583926));
this.pict('at0', <dynamic>[(-560), (-270), 2320, 1300], 1);
if (((this.fade < 1) && (this.oldN != ''))) { this.pict(this.oldN, this.old, 1); }
this.pict(this.cur, this.regn, this.fade);
if ((hxField(this.la, 'r') == true)) { this.route(); }
if (((this.ft >= 1) || true)) { { dynamic l_o = ((this.ft < 1) ? kg_U.max(0, (1 - (this.ft * 6))) : 1);
if (((this.laid == true) || (this.ft < 1))) { { dynamic l_g = 0;
dynamic l_g__1 = this.OV.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_m = hxGet(this.OV, ((this.OV.length - 1) - l_i));
if (!(hxField(l_m, 'on') == true)) { continue; }
dynamic l_x = ((((hxField(l_m, 'ax') - hxField(this.cam, 'x')) / hxField(this.cam, 's')) + (this.mw / 2)) + hxField(l_m, 'dx'));
dynamic l_yy = ((((hxField(l_m, 'ay') - hxField(this.cam, 'y')) / hxField(this.cam, 's')) + (this.mh / 2)) + hxField(l_m, 'dy'));
if (((l_o < 1) && (this.laid == false))) { { this.p.save();
this.p.alpha(l_o);
hxField(l_m, 'd')(l_x, l_yy);
this.p.restore(); } } else { if ((this.laid == true)) { { hxField(l_m, 'd')(l_x, l_yy);
if ((hxField(l_m, 'f') != null)) { this.a.spot(((l_X0 + l_x) - 20), ((l_T + l_yy) - 20), 40, 40, hxField(l_m, 'f')); } } } } } } } } }
dynamic l_v = hxGet(this.V, this.idx);
dynamic l_er = 0;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.D, 'eras').length;
while ((l_g__2 < l_g__3)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((kg_Atlas.num(hxGet(hxGet(hxField(this.D, 'eras'), l_i__1), 0)) <= kg_Atlas.num(hxField(l_v, 'y')))) { (l_er = l_i__1); } } }
dynamic l_ec = kg_Atlas.col(hxGet(hxGet(hxField(this.D, 'eras'), l_er), 1));
dynamic l_en2 = this.u(hxAdd('era', l_er), null);
dynamic l_ds = this.date0(HxMath.round(this.shownY));
dynamic l_hw = (kg_U.max(this.p.width(l_en2, 12, true), this.p.width(l_ds, 23, true)) + 24);
dynamic l_hx2 = ((this.a.rtl == true) ? (8 + (l_hw / 2)) : (8 + (l_hw / 2)));
this.a.box(8, 8, l_hw, 52, 12, (-1039196373));
this.a.edge(8, 8, l_hw, 52, 12, kg_U.al(l_ec, 0.6), 1);
this.a.txt(l_en2, l_hx2, 21, 12, l_ec, true, null, null);
this.a.txt(l_ds, l_hx2, 42, 23, (-725799), true, null, null);
dynamic l_nt = this.u(((kg_Atlas.num(hxField(l_v, 'y')) >= 1918) ? 'noteModern' : 'noteOld'), null);
this.a.halo(l_nt, (this.mw / 2), (this.mh - 11), 10.5, (-2760995), (-1341253599), 3, null);
if (((this.routes.length > 0) && (hxField(this.la, 'r') == true))) { { dynamic l_rt = ((hxField(l_v, 'routeType') == null) ? 'conquest' : hxField(l_v, 'routeType'));
dynamic l_s = this.u(hxAdd('rt_', l_rt), null);
dynamic l_ww = (this.p.width(l_s, 11.5, true) + 46);
this.a.box(8, 66, l_ww, 24, 12, (-1290854613));
this.a.seg(18, 78, 36, 78, kg_Atlas.col(HxReflect.field(hxField(this.D, 'rt'), l_rt)), 3);
this.a.txt(l_s, (44 + ((l_ww - 46) / 2)), 78, 11.5, (-725799), true, null, null); } }
this.p.restore();
dynamic l_tl_0_0 = '＋';
dynamic l_tl_0_1 = 'i';
dynamic l_tl_1_0 = '−';
dynamic l_tl_1_1 = 'o';
dynamic l_tl_2_0 = '⌖';
dynamic l_tl_2_1 = 'f';
dynamic l_tl_3_0 = '☰';
dynamic l_tl_3_1 = 'l';
{ { dynamic l_k = l_tl_0_1;
this.round(l_tl_0_0, ((l_X0 + this.mw) - 48), (l_T + 8), 42, () { l_gthis.tool(l_k); }, null, null); }
{ dynamic l_k__1 = l_tl_1_1;
this.round(l_tl_1_0, ((l_X0 + this.mw) - 48), ((l_T + 8) + 50), 42, () { l_gthis.tool(l_k__1); }, null, null); }
{ dynamic l_k__2 = l_tl_2_1;
this.round(l_tl_2_0, ((l_X0 + this.mw) - 48), ((l_T + 8) + 100), 42, () { l_gthis.tool(l_k__2); }, null, null); }
{ dynamic l_k__3 = l_tl_3_1;
this.round(l_tl_3_0, ((l_X0 + this.mw) - 48), ((l_T + 8) + 150), 42, () { l_gthis.tool(l_k__3); }, null, null); } }
this.deck(l_X0);
this.panel(l_WW, l_H); }
  dynamic round(dynamic l_s, dynamic l_x, dynamic l_yy, dynamic l_z, dynamic l_f, [dynamic l_on, dynamic l_sz]) { l_on ??= false; l_sz ??= 20; this.a.box(l_x, l_yy, l_z, l_z, (l_z / 2), ((l_on == true) ? (-1720452) : ((this.a.pressed(l_x, l_yy, l_z, l_z) == true) ? (-13282454) : (-535352518))));
this.a.edge(l_x, l_yy, l_z, l_z, (l_z / 2), (-12229510), 1);
this.a.txt(l_s, (l_x + (l_z / 2)), (l_yy + (l_z / 2)), l_sz, ((l_on == true) ? (-15068666) : (-725799)), true, null, null);
this.a.spot(l_x, l_yy, l_z, l_z, l_f); }
  dynamic tool(dynamic l_k) { if (((l_k == 'i') || (l_k == 'o'))) { { this.manual();
this.fly(<String, dynamic>{'x': hxField(this.cam, 'x'), 'y': hxField(this.cam, 'y'), 's': kg_U.clamp((hxField(this.cam, 's') * ((l_k == 'i') ? 0.7 : 1.4)), 0.12, 4)}, 0.3); } } else { if ((l_k == 'f')) { { (this.mode = 'auto');
this.fly(this.target(), 0.7); } } else { this.layersCard(); } } }
  dynamic layersCard() { dynamic l_gthis = this;
dynamic l_b; l_b = (dynamic l_s, dynamic l_on, dynamic l_f) { return <String, dynamic>{'t': hxAdd(((l_on == true) ? '☑ ' : '☐ '), l_s), 'f': () { l_f();
(l_gthis.dirty = true);
(l_gthis.laid = false);
l_gthis.marksOf();
l_gthis.layersCard(); }, 'main': false}; };
dynamic l_c; l_c = (dynamic l_s__1, dynamic l_k) { return <String, dynamic>{'t': hxAdd(((l_gthis.mode == l_k) ? '◉ ' : '○ '), l_s__1), 'f': () { (l_gthis.mode = l_k);
l_gthis.fly(l_gthis.target(), 0.8);
l_gthis.a.shut(); }, 'main': false}; };
this.a.show('', this.u('lyOn', null), '', <dynamic>[<String, dynamic>{'t': this.u('close', null), 'f': this.a.shut, 'main': true}, l_b(this.u('lyBible', null), hxField(this.la, 'b'), () { (hxPut(l_gthis.la, 'b', !(hxField(l_gthis.la, 'b') == true))); }), l_b(this.u('lyRoutes', null), hxField(this.la, 'r'), () { (hxPut(l_gthis.la, 'r', !(hxField(l_gthis.la, 'r') == true))); }), l_b(this.u('lySeals', null), hxField(this.la, 's'), () { (hxPut(l_gthis.la, 's', !(hxField(l_gthis.la, 's') == true))); }), l_b(this.u('lyNames', null), hxField(this.la, 'n'), () { (hxPut(l_gthis.la, 'n', !(hxField(l_gthis.la, 'n') == true))); }), l_b(this.u('lyRelief', null), hxField(this.la, 'm'), () { (hxPut(l_gthis.la, 'm', !(hxField(l_gthis.la, 'm') == true)));
l_gthis.p.drop('at0'); }), l_c(hxAdd(hxAdd(this.u('camera', null), ': '), this.u('camFollow', null)), 'auto'), l_c(hxAdd(hxAdd(this.u('camera', null), ': '), this.u('camLevant', null)), 'levant'), l_c(hxAdd(hxAdd(this.u('camera', null), ': '), this.u('camAll', null)), 'all')], this.a.shut, null); }
  dynamic route() { dynamic l_gthis = this;
dynamic l_v = hxGet(this.V, this.idx);
dynamic l_rt = ((hxField(l_v, 'routeType') == null) ? 'conquest' : hxField(l_v, 'routeType'));
dynamic l_c = kg_Atlas.col(HxReflect.field(hxField(this.D, 'rt'), l_rt));
dynamic l_many = (this.routes.length > 1);
{ dynamic l_g = 0;
dynamic l_g__1 = this.routes.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_r = hxGet(this.routes, l_k);
dynamic l_e = kg_U.clamp(((this.rT - (l_k * 0.18)) / kg_U.min(1.4, (this.speed * 0.4))), 0, 1);
dynamic l_len = (hxGet(this.rLen, l_k) * (1 - HxMath.pow((1 - l_e), 3)));
if ((l_len <= 0)) { continue; }
dynamic l_stretch; l_stretch = (dynamic l_a0, dynamic l_a1) { dynamic l_t = 0.0;
dynamic l_on = false;
{ dynamic l_g__2 = 1;
dynamic l_g__3 = l_r.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_A = hxGet(l_r, (l_i - 1));
dynamic l_B = hxGet(l_r, l_i);
dynamic l_d = kg_U.hyp((hxGet(l_B, 0) - hxGet(l_A, 0)), (hxGet(l_B, 1) - hxGet(l_A, 1)));
if (((((l_t + l_d) > l_a0) && (l_t < l_a1)) && (l_d > 0))) { { dynamic l_s0 = kg_U.max(0, ((l_a0 - l_t) / l_d));
dynamic l_s1 = kg_U.min(1, ((l_a1 - l_t) / l_d));
if (!(l_on == true)) { { (l_on = true);
l_gthis.p.to(l_gthis.sx1((hxGet(l_A, 0) + ((hxGet(l_B, 0) - hxGet(l_A, 0)) * l_s0))), l_gthis.sy1((hxGet(l_A, 1) + ((hxGet(l_B, 1) - hxGet(l_A, 1)) * l_s0)))); } }
l_gthis.p.line(l_gthis.sx1((hxGet(l_A, 0) + ((hxGet(l_B, 0) - hxGet(l_A, 0)) * l_s1))), l_gthis.sy1((hxGet(l_A, 1) + ((hxGet(l_B, 1) - hxGet(l_A, 1)) * l_s1)))); } }
(l_t = (l_t + l_d)); } } };
this.p.begin();
l_stretch(0, l_len);
this.p.stroke((-1945429984), 7);
this.p.stroke(l_c, ((l_many == true) ? 2.6 : 3.2));
if ((l_e >= 1)) { { dynamic l_st = (22 * hxField(this.cam, 's'));
dynamic l_o = ((this.rT * 26) * hxMod(hxField(this.cam, 's'), l_st));
this.p.begin();
while ((l_o < l_len)) { l_stretch(l_o, (l_o + (4 * hxField(this.cam, 's'))));
(l_o = (l_o + l_st)); }
this.p.stroke((-1073742871), 1.5);
dynamic l_z = hxGet(l_r, (l_r.length - 1));
dynamic l_y = hxGet(l_r, (l_r.length - 2));
dynamic l_an = HxMath.atan2((hxGet(l_z, 1) - hxGet(l_y, 1)), (hxGet(l_z, 0) - hxGet(l_y, 0)));
this.p.save();
this.p.move(this.sx1(hxGet(l_z, 0)), this.sy1(hxGet(l_z, 1)));
this.p.turn(l_an);
this.p.begin();
this.p.to((-9), (-6));
this.p.line(3, 0);
this.p.line((-9), 6);
this.p.line((-6), 0);
this.p.close();
this.p.fill(l_c, false);
this.p.stroke((-16050144), 1.2);
this.p.restore();
if ((!(l_many == true) || (l_k == 0))) { { dynamic l_w = (l_len * kg_U.min(0.97, (hxMod(this.rT, 3.6) / 3.6)));
dynamic l_t__1 = 0.0;
{ dynamic l_g__4 = 1;
dynamic l_g__5 = l_r.length;
while ((l_g__4 < l_g__5)) { dynamic l_i__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_A__1 = hxGet(l_r, (l_i__1 - 1));
dynamic l_B__1 = hxGet(l_r, l_i__1);
dynamic l_d__1 = kg_U.hyp((hxGet(l_B__1, 0) - hxGet(l_A__1, 0)), (hxGet(l_B__1, 1) - hxGet(l_A__1, 1)));
if ((((l_t__1 + l_d__1) >= l_w) && (l_d__1 > 0))) { { dynamic l_q = ((l_w - l_t__1) / l_d__1);
dynamic l_x = this.sx1((hxGet(l_A__1, 0) + ((hxGet(l_B__1, 0) - hxGet(l_A__1, 0)) * l_q)));
dynamic l_yy = this.sy1((hxGet(l_A__1, 1) + ((hxGet(l_B__1, 1) - hxGet(l_A__1, 1)) * l_q)));
dynamic l_ic = (((l_rt == 'trade') && (kg_Atlas.num(hxField(l_v, 'y')) == (-100))) ? 7 : HxArr.indexOf(<dynamic>['conquest', 'trade', 'migration', 'exile', 'journey', 'pipeline', 'biblical'], l_rt, null));
this.a.disc(l_x, l_yy, 12, (-15786197));
this.a.ring(l_x, l_yy, 12, l_c, 1.8);
this.p.img('atlas-icons.png', (l_ic * 64), 0, 64, 64, (l_x - 11), (l_yy - 11), 22, 22);
break; } }
(l_t__1 = (l_t__1 + l_d__1)); } } } } } } } } }
  dynamic sx1(dynamic l_x) { return (((l_x - hxField(this.cam, 'x')) / hxField(this.cam, 's')) + (this.mw / 2)); }
  dynamic sy1(dynamic l_y) { return (((l_y - hxField(this.cam, 'y')) / hxField(this.cam, 's')) + (this.mh / 2)); }
  dynamic deck(dynamic l_X0) { dynamic l_gthis = this;
dynamic l_y0 = this.deckY;
dynamic l_n = this.V.length;
this.a.box(l_X0, l_y0, this.mw, 92, 0, (-15720919));
this.round('‹', (l_X0 + 10), (l_y0 + 6), 40, () { (l_gthis.playing = false);
l_gthis.go((l_gthis.idx - 1), null); }, false, 26);
this.round(((this.playing == true) ? '❚❚' : '▶'), (l_X0 + 56), (l_y0 + 4), 44, () { if ((!(l_gthis.playing == true) && (l_gthis.idx >= (l_n - 1)))) { l_gthis.go(0, null); }
(l_gthis.playing = !(l_gthis.playing == true));
(l_gthis.pt = 0);
if (((l_gthis.playing == true) && (l_gthis.mode == 'manual'))) { { (l_gthis.mode = 'auto');
l_gthis.fly(l_gthis.target(), 0.6); } } }, true, 15);
if ((this.playing == true)) { { this.p.begin();
this.p.arc((l_X0 + 78), (l_y0 + 26), 24, 24, -1.57079632679489656, (-1.57079632679489656 + (6.283185307179586 * kg_U.min(0.999, (this.pt / this.speed)))));
this.p.stroke((-3120), 3); } }
this.round('›', (l_X0 + 106), (l_y0 + 6), 40, () { (l_gthis.playing = false);
l_gthis.go((l_gthis.idx + 1), null); }, false, 26);
this.a.txt(hxAdd(hxAdd((this.idx + 1), ' / '), l_n), (l_X0 + 158), (l_y0 + 26), 14, this.dim, true, (-1), null);
dynamic l_k = ((this.speed > 6) ? 0 : ((this.speed > 3) ? 1 : 2));
dynamic l_s = this.u(hxGet(<dynamic>['slow', 'normal', 'fast'], l_k), null);
dynamic l_ww = (this.p.width(l_s, 13, true) + 40);
this.a.box((((l_X0 + this.mw) - l_ww) - 10), (l_y0 + 9), l_ww, 34, 17, (-14731962));
this.a.txt(hxAdd('⏱ ', l_s), (((l_X0 + this.mw) - (l_ww / 2)) - 10), (l_y0 + 26), 13, this.ink, true, 0, (l_ww - 10));
this.a.spot((((l_X0 + this.mw) - l_ww) - 10), (l_y0 + 6), l_ww, 40, () { (l_gthis.speed = hxGet(<dynamic>[4.2, 2.2, 7.0], l_k)); });
dynamic l_x0 = (l_X0 + 12);
dynamic l_tw = (this.mw - 24);
dynamic l_yy = (l_y0 + 54);
dynamic l_er = hxField(this.D, 'eras');
{ dynamic l_g = 0;
dynamic l_g__1 = l_er.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_A = (-1);
dynamic l_B = l_n;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_n;
while ((l_g__2 < l_g__3)) { dynamic l_j = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((l_A < 0) && (kg_Atlas.num(hxField(hxGet(this.V, l_j), 'y')) >= kg_Atlas.num(hxGet(hxGet(l_er, l_i), 0))))) { (l_A = l_j); } } }
if (((l_i + 1) < l_er.length)) { { (l_B = (-1));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_n;
while ((l_g__4 < l_g__5)) { dynamic l_j__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
if (((l_B < 0) && (kg_Atlas.num(hxField(hxGet(this.V, l_j__1), 'y')) >= kg_Atlas.num(hxGet(hxGet(l_er, (l_i + 1)), 0))))) { (l_B = l_j__1); } } } } }
if (((l_A < 0) || (l_B <= l_A))) { continue; }
dynamic l_bx = (l_x0 + ((l_tw * l_A) / l_n));
dynamic l_bw = ((l_tw * (l_B - l_A)) / l_n);
dynamic l_on = ((this.idx >= l_A) && (this.idx < l_B));
this.a.box((l_bx + 0.5), l_yy, (l_bw - 1), 18, 3, kg_U.al(kg_Atlas.col(hxGet(hxGet(l_er, l_i), 1)), ((l_on == true) ? 1 : 0.55)));
dynamic l_s2 = this.u(hxAdd('era', l_i), null);
if ((this.p.width(l_s2, 9.5, true) < (l_bw - 4))) { this.a.txt(l_s2, (l_bx + (l_bw / 2)), (l_yy + 9), 9.5, (-15068666), true, null, null); } } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = l_n;
while ((l_g__6 < l_g__7)) { dynamic l_j__2 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
this.a.box(((l_x0 + ((l_tw * (l_j__2 + 0.5)) / l_n)) - 0.75), (l_yy + 20), 1.5, ((hxField(hxGet(this.V, l_j__2), 'k') == 0) ? 5 : 8), 0, ((hxField(hxGet(this.V, l_j__2), 'k') == 1) ? (-801464) : ((hxField(hxGet(this.V, l_j__2), 'k') == 2) ? (-6302465) : (-10520699)))); } }
dynamic l_tx = (l_x0 + ((l_tw * (this.idx + 0.5)) / l_n));
this.a.box((l_tx - 3), (l_yy - 5), 6, 34, 3, (-3120)); }
  dynamic panel(dynamic l_WW, dynamic l_H) { dynamic l_X1; if ((this.side == true)) { { 
l_X1 = ((this.a.rtl == true) ? 0.0 : this.mw); } } else { l_X1 = 0.0; }
dynamic l_n0 = this.a.spots.length;
this.p.save();
this.p.begin();
this.p.round(l_X1, this.py0, this.panW, (l_H - this.py0), 0);
this.p.clip(false);
this.a.box(l_X1, this.py0, this.panW, (l_H - this.py0), 0, this.paper);
(this.W = l_WW);
(this.HH = l_H);
(this.w = kg_U.min((this.panW - 24), 760));
(this.x = (l_X1 + ((this.panW - this.w) / 2)));
(this.y = ((this.py0 + 12) - this.sy));
(this.dry = false);
this.build();
(this.smax = kg_U.max(0, ((((this.y + this.sy) + this.a.bottom) + 20) - l_H)));
if (((this.goal != null) && (this.marks.exists(this.goal) == true))) { { (this.sy = kg_U.clamp((((this.marks.get(this.goal) + this.a.top) - this.py0) - 30), 0, this.smax));
(this.goal = null);
this.a.touch(); } }
(this.sy = kg_U.clamp(this.sy, 0, this.smax));
if ((this.smax > 0)) { this.a.box(((this.a.rtl == true) ? (l_X1 + 2) : ((l_X1 + this.panW) - 5)), ((this.py0 + 4) + ((((l_H - this.py0) - 60) * this.sy) / this.smax)), 3, 46, 1.5, 1726332796); }
this.p.restore();
{ dynamic l_g = l_n0;
dynamic l_g__1 = this.a.spots.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_s = hxGet(this.a.spots, l_i);
dynamic l_e = (hxField(l_s, 'y') + hxField(l_s, 'h'));
if ((hxField(l_s, 'y') < this.py0)) { { (hxPut(l_s, 'y', this.py0));
(hxPut(l_s, 'h', kg_U.max(0, (l_e - this.py0)))); } } } } }
  dynamic build() { dynamic l_gthis = this;
if ((this.D == null)) { return null; }
dynamic l_v = hxGet(this.V, this.idx);
dynamic l_ar = this.active(hxField(l_v, 'y'));
this.inCard(() { dynamic l_gthis__1 = l_gthis;
dynamic l_gthis__2 = l_gthis;
dynamic l_g = HxStringMap();
l_g.set('n', hxAdd('', (l_gthis.idx + 1)));
l_g.set('all', hxAdd('', l_gthis.V.length));
l_gthis__1.say(l_gthis__2.u('sceneOf', l_g), 12.5, l_gthis.gold, true, (-1), 4);
l_gthis.say(l_gthis.ev(l_gthis.idx, 'title'), 21, l_gthis.ink, true, (-1), 6);
l_gthis.words(l_gthis.ev(l_gthis.idx, 'desc'));
dynamic l_r = l_gthis.ev(l_gthis.idx, 'refs');
if (((l_r != '') && (hxField(l_gthis.la, 'b') == true))) { l_gthis.say(hxAdd('✦ ', l_r), 14.5, l_gthis.gold, null, null, null); }
dynamic l_s = l_gthis.ev(l_gthis.idx, 'src');
if ((l_s != '')) { l_gthis.say(hxAdd(hxAdd(l_gthis.u('sources', null), ': '), l_s), 12.5, l_gthis.dim, null, null, null); }
if ((hxField(l_v, 'more') == 'alphabet')) { l_gthis.chips(<dynamic>[<String, dynamic>{'t': hxAdd('📜 ', l_gthis.u('alphabet', null)), 'on': false, 'f': () { l_gthis.p.call('page', 'alphabet'); }}], 13, null); }
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(l_v, 'cities');
while ((l_g__2 < l_g__3.length)) { dynamic l_n = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((HxReflect.field(hxField(l_gthis.D, 'cities'), l_n) != null)) { HxArr.push(l_g__1, l_n); } } }
dynamic l_cs = l_g__1;
if ((l_cs.length > 0)) { { dynamic l_gthis__3 = l_gthis;
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_cs.length)) { dynamic l_n__1 = hxGet(l_cs, l_g__5);
(l_g__5 = l_g__5 + 1);
HxArr.push(l_g__4, <String, dynamic>{'t': hxAdd('📍 ', l_gthis.CN(l_n__1)), 'on': false, 'f': () { dynamic l_c = kg_Atlas.P(HxReflect.field(hxField(l_gthis.D, 'cities'), l_n__1));
l_gthis.manual();
l_gthis.fly(<String, dynamic>{'x': hxGet(l_c, 0), 'y': hxGet(l_c, 1), 's': kg_U.min(hxField(l_gthis.cam, 's'), 0.55)}, 0.7); }}); } }
l_gthis__3.chips(l_g__4, 13.5, null); } } }, null, null, null);
this.inCard(() { dynamic l_gthis__4 = l_gthis;
dynamic l_tmp = hxAdd(l_gthis.u('powers', null), ' · ');
dynamic l_gthis__5 = l_gthis;
dynamic l_g__6 = HxStringMap();
l_g__6.set('n', hxAdd('', l_ar.length));
l_gthis__4.h3(hxAdd(l_tmp, l_gthis__5.u('onMap', l_g__6)));
dynamic l_l = HxArr.copy(l_ar);
HxArr.sort(l_l, (dynamic l_b, dynamic l_c__1) { dynamic l_d = (((hxField(l_b, 'ref') == true) ? 1 : 0) - ((hxField(l_c__1, 'ref') == true) ? 1 : 0));
if ((l_d != 0)) { return l_d; } else { if ((kg_Atlas.num(hxField(l_b, 'start')) < kg_Atlas.num(hxField(l_c__1, 'start')))) { return (-1); } else { return 1; } } });
dynamic l_nc = ((l_gthis.w > 520) ? 2 : 1);
dynamic l_i = 0;
while ((l_i < l_l.length)) { dynamic l_i0 = l_i;
l_gthis.cols(l_nc, (dynamic l_k) { if (((l_i0 + l_k) >= l_l.length)) { return null; }
dynamic l_e = hxGet(l_l, (l_i0 + l_k));
dynamic l_h = 48.0;
dynamic l_on = (hxField(l_e, 'id') == l_gthis.sel);
if ((l_gthis.seen(l_h) == true)) { { l_gthis.a.box(l_gthis.x, l_gthis.y, l_gthis.w, (l_h - 4), 10, ((l_on == true) ? (-13940128) : l_gthis.soft));
l_gthis.seal(hxField(l_e, 'id'), ((l_gthis.a.rtl == true) ? ((l_gthis.x + l_gthis.w) - 42) : (l_gthis.x + 4)), (l_gthis.y + 3), 38);
dynamic l_tx = ((l_gthis.a.rtl == true) ? ((l_gthis.x + l_gthis.w) - 50) : (l_gthis.x + 50));
dynamic l_s__1 = l_gthis.span(l_e);
dynamic l_yw = l_gthis.p.width(l_s__1, 11, false);
l_gthis.a.txt(l_gthis.en(l_e), l_tx, (l_gthis.y + 15), 14.5, l_gthis.ink, true, ((l_gthis.a.rtl == true) ? 1 : (-1)), (l_gthis.w - 60));
l_gthis.a.txt(l_s__1, l_tx, (l_gthis.y + 32), 11.5, l_gthis.dim, false, ((l_gthis.a.rtl == true) ? 1 : (-1)), (l_gthis.w - 60));
l_gthis.a.spot(l_gthis.x, l_gthis.y, l_gthis.w, (l_h - 4), () { l_gthis.choose(l_e); }); } }
(l_gthis.y = (l_gthis.y + l_h)); }, 8);
(l_i = (l_i + l_nc)); } }, null, null, null);
dynamic l_e__1 = <dynamic>[null];
{ dynamic l_g__7 = 0;
dynamic l_g__8 = this.E;
while ((l_g__7 < l_g__8.length)) { dynamic l_q = hxGet(l_g__8, l_g__7);
(l_g__7 = l_g__7 + 1);
if ((hxField(l_q, 'id') == this.sel)) { (hxSet(l_e__1, 0, l_q)); } } }
this.mark('detail');
this.inCard(() { if ((hxGet(l_e__1, 0) == null)) { { l_gthis.note(l_gthis.u('transition', null));
return null; } }
if ((l_gthis.seen(70) == true)) { l_gthis.seal(hxField(hxGet(l_e__1, 0), 'id'), ((l_gthis.a.rtl == true) ? ((l_gthis.x + l_gthis.w) - 64) : l_gthis.x), l_gthis.y, 64); }
dynamic l_x0 = l_gthis.x;
dynamic l_w0 = l_gthis.w;
(l_gthis.w = (l_gthis.w - 76));
if (!(l_gthis.a.rtl == true)) { (l_gthis.x = (l_gthis.x + 76)); }
dynamic l_y0 = l_gthis.y;
l_gthis.say(l_gthis.span(hxGet(l_e__1, 0)), 12.5, l_gthis.gold, true, (-1), 2);
l_gthis.say(l_gthis.en(hxGet(l_e__1, 0)), 19, l_gthis.ink, true, (-1), 2);
l_gthis.say(hxAdd(hxAdd(l_gthis.u('centre', null), ': '), l_gthis.CN(hxField(hxGet(l_e__1, 0), 'city'))), 13, l_gthis.dim, false, (-1), 4);
(l_gthis.x = l_x0);
(l_gthis.w = l_w0);
(l_gthis.y = kg_U.max(l_gthis.y, (l_y0 + 70)));
if ((l_gthis.seen(12) == true)) { { dynamic l_pos; l_pos = (dynamic l_q__1) { return (((l_q__1 + 3000) / 5025) * l_gthis.w); };
l_gthis.a.box(l_gthis.x, (l_gthis.y + 3), l_gthis.w, 5, 2.5, (-14007982));
l_gthis.a.box((l_gthis.x + l_pos(kg_Atlas.num(hxField(hxGet(l_e__1, 0), 'start')))), (l_gthis.y + 1), kg_U.max(3, (l_pos(kg_U.min(2025, kg_Atlas.num(hxField(hxGet(l_e__1, 0), 'end')))) - l_pos(kg_Atlas.num(hxField(hxGet(l_e__1, 0), 'start'))))), 9, 3, kg_Atlas.col(hxField(hxGet(l_e__1, 0), 'color')));
l_gthis.a.box(((l_gthis.x + l_pos(kg_Atlas.num(hxField(l_v, 'y')))) - 1.5), (l_gthis.y - 2), 3, 15, 1, (-3120)); } }
(l_gthis.y = (l_gthis.y + 18));
l_gthis.words(l_gthis.ed(hxGet(l_e__1, 0)));
if (((hxField(l_gthis.la, 'b') == true) && (l_gthis.eb(hxGet(l_e__1, 0)) != ''))) { l_gthis.say(hxAdd('✦ ', l_gthis.eb(hxGet(l_e__1, 0))), 14.5, l_gthis.gold, null, null, null); }
l_gthis.chips(<dynamic>[<String, dynamic>{'t': hxAdd('⌖ ', l_gthis.u('showOnMap', null)), 'on': false, 'f': () { dynamic l_l__1 = <dynamic>[];
{ dynamic l_g__9 = 0;
dynamic l_g__10 = kg_Atlas.parts(hxGet(l_e__1, 0), hxField(l_v, 'y'));
while ((l_g__9 < l_g__10.length)) { dynamic l_q__2 = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
{ dynamic l_g__11 = 0;
dynamic l_g__12 = l_q__2;
while ((l_g__11 < l_g__12.length)) { dynamic l_c__2 = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
HxArr.push(l_l__1, kg_Atlas.P(l_c__2)); } } } }
l_gthis.manual();
l_gthis.fly(l_gthis.fitTo(l_l__1, 50), 0.8); }}], 14, null); }, 0, 14, ((hxGet(l_e__1, 0) == null) ? 0 : kg_Atlas.tone(kg_Atlas.col(hxField(hxGet(l_e__1, 0), 'color')), 0)));
this.inCard(() { l_gthis.faith(hxField(l_v, 'y')); }, null, null, null);
this.button(hxAdd('ⓘ ', this.u('aboutBtn', null)), this.about, null, null);
this.note(this.u('brand', null)); }
  dynamic about() { dynamic l_ab = hxField(this.L, 'about');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_ab.length)) { dynamic l_q = hxGet(l_ab, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, ((hxGet(l_q, 0) == 'h2') ? null : ((hxGet(l_q, 0) == 'h3') ? hxAdd('\n', this.upc(hxGet(l_q, 1))) : ((hxGet(l_q, 0) == 'li') ? hxAdd('•  ', hxGet(l_q, 1)) : hxGet(l_q, 1))))); } }
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = l_g;
while ((l_g__3 < l_g__4.length)) { dynamic l_v = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((l_v != null)) { HxArr.push(l_g__2, l_v); } } }
dynamic l_s = HxArr.join(l_g__2, '\n');
this.a.show('', hxGet(hxGet(l_ab, 0), 1), l_s, <dynamic>[<String, dynamic>{'t': this.u('close', null), 'f': this.a.shut, 'main': true}], this.a.shut, null); }
  dynamic faith(dynamic l_y0) { dynamic l_gthis = this;
this.h3(hxAdd('☦ ', this.u('christians', null)));
dynamic l_F = HxReflect.field(hxField(this.D, 'faith'), this.fk);
dynamic l_T = HxReflect.field(hxField(this.L, 'faith'), this.fk);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.D, 'fk');
while ((l_g__1 < l_g__2.length)) { dynamic l_k = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': hxField(HxReflect.field(hxField(this.L, 'faith'), l_k), 'name'), 'on': (l_k == this.fk), 'f': () { (l_gthis.fk = l_k); }}); } }
this.chips(l_g, 13, null);
dynamic l_pts = hxField(l_F, 'pts');
dynamic l_alt = ((hxField(l_F, 'alt') == null) ? <dynamic>[] : hxField(hxField(l_F, 'alt'), 'pts'));
dynamic l_top = 0.0;
{ dynamic l_g__3 = 0;
dynamic l_g__4 = HxArr.concat(l_pts, l_alt);
while ((l_g__3 < l_g__4.length)) { dynamic l_q = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
(l_top = kg_U.max(l_top, kg_Atlas.num(hxGet(l_q, 1))));
if ((hxField(l_q, 'length') > 4)) { (l_top = kg_U.max(l_top, kg_Atlas.num(hxGet(l_q, 4)))); } } }
dynamic l_mxv = ((l_top > 40) ? 100.0 : ((l_top > 20) ? 30.0 : 20.0));
dynamic l_h = 190.0;
if ((this.seen((l_h + 24)) == true)) { { dynamic l_x0 = (this.x + 36);
dynamic l_ww = (this.w - 46);
dynamic l_yb = (this.y + l_h);
dynamic l_YY; l_YY = (dynamic l_v) { return (l_yb - ((l_v / l_mxv) * (l_h - 24))); };
dynamic l_XX; l_XX = (dynamic l_v__1) { return (l_x0 + (kg_Atlas.fx(l_v__1) * l_ww)); };
{ { dynamic l_v__2 = 0.0;
this.a.seg(l_x0, l_YY(l_v__2), (l_x0 + l_ww), l_YY(l_v__2), 587202559, 1);
this.a.txt(hxAdd(hxInt(l_v__2), '%'), (l_x0 - 6), l_YY(l_v__2), 10.5, (-8417386), false, (() { if ((this.a.rtl == true)) { { 
return ((this.a.lg == '') ? 1 : 1); } } else { return 1; } })(), null); }
{ dynamic l_v__3 = (l_mxv / 2);
this.a.seg(l_x0, l_YY(l_v__3), (l_x0 + l_ww), l_YY(l_v__3), 587202559, 1);
this.a.txt(hxAdd(hxInt(l_v__3), '%'), (l_x0 - 6), l_YY(l_v__3), 10.5, (-8417386), false, (() { if ((this.a.rtl == true)) { { 
return ((this.a.lg == '') ? 1 : 1); } } else { return 1; } })(), null); }
{ dynamic l_v__4 = l_mxv;
this.a.seg(l_x0, l_YY(l_v__4), (l_x0 + l_ww), l_YY(l_v__4), 587202559, 1);
this.a.txt(hxAdd(hxInt(l_v__4), '%'), (l_x0 - 6), l_YY(l_v__4), 10.5, (-8417386), false, (() { if ((this.a.rtl == true)) { { 
return ((this.a.lg == '') ? 1 : 1); } } else { return 1; } })(), null); } }
{ dynamic l_g__5 = 0;
dynamic l_g__6 = <dynamic>[1, 500, 1000, 1500, 1800, 1900, 2000];
while ((l_g__5 < l_g__6.length)) { dynamic l_q__1 = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
this.a.seg(l_XX(l_q__1), l_yb, l_XX(l_q__1), (l_yb + 4), 1728053247, 1);
this.a.txt(((l_q__1 == 1) ? this.date0(1) : hxAdd('', l_q__1)), l_XX(l_q__1), (l_yb + 14), 10, (-8417386), null, null, null); } }
dynamic l_dash; l_dash = (dynamic l_x1, dynamic l_y1, dynamic l_x2, dynamic l_y2, dynamic l_c, dynamic l_lw, dynamic l_on) { if (!(l_on == true)) { { l_gthis.a.seg(l_x1, l_y1, l_x2, l_y2, l_c, l_lw);
return null; } }
dynamic l_d = kg_U.hyp((l_x2 - l_x1), (l_y2 - l_y1));
dynamic l_t = 0.0;
l_gthis.p.begin();
while ((l_t < l_d)) { dynamic l_e = kg_U.min(l_d, (l_t + 4));
l_gthis.p.to((l_x1 + (((l_x2 - l_x1) * l_t) / l_d)), (l_y1 + (((l_y2 - l_y1) * l_t) / l_d)));
l_gthis.p.line((l_x1 + (((l_x2 - l_x1) * l_e) / l_d)), (l_y1 + (((l_y2 - l_y1) * l_e) / l_d)));
(l_t = (l_t + 9)); }
l_gthis.p.stroke(l_c, l_lw); };
this.p.begin();
this.p.to(l_XX(kg_Atlas.num(hxGet(hxGet(l_pts, 0), 0))), l_yb);
{ dynamic l_g__7 = 0;
while ((l_g__7 < l_pts.length)) { dynamic l_q__2 = hxGet(l_pts, l_g__7);
(l_g__7 = l_g__7 + 1);
this.p.line(l_XX(kg_Atlas.num(hxGet(l_q__2, 0))), l_YY(kg_Atlas.num(hxGet(l_q__2, 1)))); } }
this.p.line(l_XX(kg_Atlas.num(hxGet(hxGet(l_pts, (l_pts.length - 1)), 0))), l_yb);
this.p.close();
this.p.fill(451264380, false);
{ dynamic l_g__8 = 0;
while ((l_g__8 < 2)) { dynamic l_g__9 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
dynamic l_l = ((l_g__9 == 0) ? l_alt : l_pts);
dynamic l_c__1 = ((l_g__9 == 0) ? (-7550721) : (-1720452));
{ dynamic l_g__10 = 1;
dynamic l_g__11 = l_l.length;
while ((l_g__10 < l_g__11)) { dynamic l_i = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
l_dash(l_XX(kg_Atlas.num(hxGet(hxGet(l_l, (l_i - 1)), 0))), l_YY(kg_Atlas.num(hxGet(hxGet(l_l, (l_i - 1)), 1))), l_XX(kg_Atlas.num(hxGet(hxGet(l_l, l_i), 0))), l_YY(kg_Atlas.num(hxGet(hxGet(l_l, l_i), 1))), l_c__1, 2.2, (((kg_Atlas.kd(hxGet(l_l, (l_i - 1))) != '') && ((l_g__9 == 1) || (kg_Atlas.kd(hxGet(l_l, (l_i - 1))) == 'proj'))) || ((kg_Atlas.kd(hxGet(l_l, l_i)) != '') && ((l_g__9 == 1) || (kg_Atlas.kd(hxGet(l_l, l_i)) == 'proj'))))); } }
{ dynamic l_g__12 = 0;
while ((l_g__12 < l_l.length)) { dynamic l_q__3 = hxGet(l_l, l_g__12);
(l_g__12 = l_g__12 + 1);
dynamic l_xx = l_XX(kg_Atlas.num(hxGet(l_q__3, 0)));
dynamic l_yy = l_YY(kg_Atlas.num(hxGet(l_q__3, 1)));
dynamic l_k__1 = kg_Atlas.kd(l_q__3);
if ((hxField(l_q__3, 'length') > 4)) { { this.a.seg(l_xx, l_YY(kg_Atlas.num(hxGet(l_q__3, 4))), l_xx, l_YY(kg_Atlas.num(hxGet(l_q__3, 3))), l_c__1, 1.4);
this.a.seg((l_xx - 4), l_YY(kg_Atlas.num(hxGet(l_q__3, 4))), (l_xx + 4), l_YY(kg_Atlas.num(hxGet(l_q__3, 4))), l_c__1, 1.4);
this.a.seg((l_xx - 4), l_YY(kg_Atlas.num(hxGet(l_q__3, 3))), (l_xx + 4), l_YY(kg_Atlas.num(hxGet(l_q__3, 3))), l_c__1, 1.4); } }
if (((l_k__1 == 'gov') || (l_k__1 == 'govu'))) { { this.p.begin();
this.p.to(l_xx, (l_yy - 5));
this.p.line((l_xx + 5), l_yy);
this.p.line(l_xx, (l_yy + 5));
this.p.line((l_xx - 5), l_yy);
this.p.close();
this.p.fill((-15457488), false);
this.p.stroke(l_c__1, 1.5); } } else { { this.a.disc(l_xx, l_yy, 3.4, ((l_k__1 != '') ? (-15457488) : l_c__1));
this.a.ring(l_xx, l_yy, 3.4, l_c__1, 1.5); } }
this.a.spot((l_xx - 11), (l_yy - 14), 22, 28, () { dynamic l_gthis__1 = l_gthis.a;
dynamic l_tmp;
if ((kg_Atlas.num(hxGet(l_q__3, 0)) < 1000)) { { dynamic l_gthis__2 = l_gthis;
dynamic l_g__13 = HxStringMap();
l_g__13.set('d', l_gthis.date0(kg_Atlas.num(hxGet(l_q__3, 0))));
(l_tmp = l_gthis__2.u('circa', l_g__13)); } } else { (l_tmp = hxAdd('', hxInt(kg_Atlas.num(hxGet(l_q__3, 0))))); }
dynamic l_tmp__1 = hxAdd(hxAdd(hxAdd(l_tmp, ': '), HxStd.string(hxGet(l_q__3, 1))), '%');
dynamic l_tmp__2;
if ((hxField(l_q__3, 'length') > 4)) { { dynamic l_gthis__3 = l_gthis;
dynamic l_g__14 = HxStringMap();
l_g__14.set('a', HxStd.string(hxGet(l_q__3, 3)));
l_g__14.set('b', HxStd.string(hxGet(l_q__3, 4)));
(l_tmp__2 = hxAdd(hxAdd(' (', l_gthis__3.u('srcRange', l_g__14)), ')')); } } else { (l_tmp__2 = ''); }
l_gthis__1.say(hxAdd(hxAdd(l_tmp__1, l_tmp__2), ((l_k__1 != '') ? hxAdd(' — ', l_gthis.u(hxAdd('pt_', l_k__1), null)) : '')), 6); }); } } } }
if ((l_alt.length > 0)) { this.a.txt(hxAdd('— ', hxField(l_T, 'alt')), (l_x0 + l_ww), (this.y + 12), 11, (-7550721), false, ((this.a.rtl == true) ? (-1) : 1), l_ww); }
if ((l_y0 >= 1)) { { dynamic l_xx__1 = l_XX(kg_U.min(2025, l_y0));
l_dash(l_xx__1, (this.y + 16), l_xx__1, l_yb, (-6302465), 1.2, true); } } } }
(this.y = (this.y + (l_h + 28)));
dynamic l_v__5 = HxMath.NaN;
dynamic l_est = false;
if ((((l_y0 >= 1) && (l_y0 >= kg_Atlas.num(hxGet(hxGet(l_pts, 0), 0)))) && (l_y0 <= (kg_Atlas.num(hxGet(hxGet(l_pts, (l_pts.length - 1)), 0)) + 5)))) { { (l_v__5 = kg_Atlas.num(hxGet(hxGet(l_pts, (l_pts.length - 1)), 1)));
(l_est = ((kg_Atlas.kd(hxGet(l_pts, (l_pts.length - 1))) == 'est') || (kg_Atlas.kd(hxGet(l_pts, (l_pts.length - 1))) == 'proj')));
{ dynamic l_g__15 = 1;
dynamic l_g__16 = l_pts.length;
while ((l_g__15 < l_g__16)) { dynamic l_i__1 = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
dynamic l_A = hxGet(l_pts, (l_i__1 - 1));
dynamic l_B = hxGet(l_pts, l_i__1);
if (((l_y0 >= kg_Atlas.num(hxGet(l_A, 0))) && (l_y0 <= kg_Atlas.num(hxGet(l_B, 0))))) { { dynamic l_q__4 = ((l_y0 - kg_Atlas.num(hxGet(l_A, 0))) / kg_U.max(1, (kg_Atlas.num(hxGet(l_B, 0)) - kg_Atlas.num(hxGet(l_A, 0)))));
(l_v__5 = (kg_Atlas.num(hxGet(l_A, 1)) + ((kg_Atlas.num(hxGet(l_B, 1)) - kg_Atlas.num(hxGet(l_A, 1))) * l_q__4)));
dynamic l_k__2 = ((kg_Atlas.kd(l_A) != '') ? kg_Atlas.kd(l_A) : kg_Atlas.kd(l_B));
(l_est = ((l_k__2 == 'est') || (l_k__2 == 'proj')));
break; } } } } } }
if ((HxMath.isNaN(l_v__5) == true)) { { dynamic l_tmp__3;
if ((l_y0 < 30)) { (l_tmp__3 = this.u('beforeChrist', null)); } else { { dynamic l_g__17 = HxStringMap();
l_g__17.set('d', this.date0(l_y0));
(l_tmp__3 = this.u('noCount', l_g__17)); } }
this.words(l_tmp__3); } } else { { dynamic l_pl = hxField(l_T, 'place');
if ((l_pl == '')) { (l_pl = (((this.fk == 'region') || (this.fk == 'holy')) ? hxAdd('the ', hxField(l_T, 'name')) : hxField(l_T, 'name'))); }
dynamic l_tmp__4 = ((l_v__5 < 1) ? hxAdd('', (HxMath.round((l_v__5 * 10)) / 10)) : hxAdd('', HxMath.round(l_v__5)));
dynamic l_g__18 = HxStringMap();
l_g__18.set('place', l_pl);
l_g__18.set('est', ((l_est == true) ? this.u('anEstimate', null) : ''));
l_g__18.set('d', this.date0(l_y0));
this.say(hxAdd(hxAdd(l_tmp__4, '% '), this.u('faithNow', l_g__18)), 17, this.brand, true, null, null); } }
this.words(hxField(l_T, 'why'));
this.note(this.u('faithLegend', null));
this.say(this.u('faithSources', null), 13.5, this.dim, true, (-1), 4);
{ dynamic l_g__19 = 0;
dynamic l_g__20 = hxField(l_T, 'src');
while ((l_g__19 < l_g__20.length)) { dynamic l_q__5 = hxGet(l_g__20, l_g__19);
(l_g__19 = l_g__19 + 1);
this.say(hxAdd('•  ', HxStd.string(l_q__5)), 13, this.dim, false, (-1), 4); } } }
  dynamic down(dynamic l_x, dynamic l_y) { (this.lx = l_x);
(this.ly = l_y);
(this.mv = false);
dynamic l_X0 = this.mx();
if (((((l_x >= l_X0) && (l_x < (l_X0 + this.mw))) && (l_y < this.deckY)) && (l_y >= this.a.top))) { (this.grabM = 1); } else { if ((((l_x >= l_X0) && (l_x < (l_X0 + this.mw))) && (l_y < (this.deckY + 92)))) { { (this.grabM = 2);
if ((l_y > (this.deckY + 46))) { this.scrub(l_x); } } } else { { (this.grabM = 0);
super.down(l_x, l_y); } } } }
  dynamic scrub(dynamic l_x) { dynamic l_i = kg_U.clampI(HxMath.floor(((((l_x - this.mx()) - 12) / (this.mw - 24)) * this.V.length)), 0, (this.V.length - 1));
(this.playing = false);
if ((l_i != this.idx)) { this.go(l_i, true); } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.grabM == 1)) { { if ((!(this.mv == true) && (kg_U.hyp((l_x - this.lx), (l_y - this.ly)) < 5))) { return null; }
if (!(this.mv == true)) { { (this.mv = true);
this.manual(); } }
(this.cam = <String, dynamic>{'x': (hxField(this.cam, 'x') - ((l_x - this.lx) * hxField(this.cam, 's'))), 'y': (hxField(this.cam, 'y') - ((l_y - this.ly) * hxField(this.cam, 's'))), 's': hxField(this.cam, 's')});
(this.lx = l_x);
(this.ly = l_y); } } else { if ((this.grabM == 2)) { { if ((this.ly > (this.deckY + 46))) { this.scrub(l_x); } } } else { super.move(l_x, l_y); } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.grabM == 1)) { { (this.grabM = 0);
if ((this.mv == true)) { { (this.dirty = true);
(this.laid = false); } } else { this.tapMap((l_x - this.mx()), (l_y - this.a.top)); } } } else { if ((this.grabM == 2)) { (this.grabM = 0); } else { super.up(l_x, l_y); } } }
  dynamic tapMap(dynamic l_x, dynamic l_yy) { dynamic l_ux = (((l_x - (this.mw / 2)) * hxField(this.cam, 's')) + hxField(this.cam, 'x'));
dynamic l_uy = (((l_yy - (this.mh / 2)) * hxField(this.cam, 's')) + hxField(this.cam, 'y'));
dynamic l_lon = (((l_ux - 600) / (27.0 * kg_Atlas.CX)) + 38);
dynamic l_lat = (32.5 - ((l_uy - 365) / 27.0));
dynamic l_b = null;
dynamic l_bd = 1e9;
{ dynamic l_g = 0;
dynamic l_g__1 = this.active(hxField(hxGet(this.V, this.idx), 'y'));
while ((l_g < l_g__1.length)) { dynamic l_e = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_Atlas.parts(l_e, hxField(hxGet(this.V, this.idx), 'y'));
while ((l_g__2 < l_g__3.length)) { dynamic l_q = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((kg_Atlas.inside(l_lon, l_lat, l_q) == true)) { { dynamic l_d = (kg_Atlas.area(l_q) + ((hxField(l_e, 'ref') == true) ? 1e6 : 0));
if ((l_d < l_bd)) { { (l_bd = l_d);
(l_b = l_e); } } } } } } } }
if ((l_b != null)) { this.choose(l_b); } }
  dynamic zoom(dynamic l_f, dynamic l_x, dynamic l_y) { if ((((l_y > this.deckY) || (l_x < this.mx())) || (l_x > (this.mx() + this.mw)))) { return null; }
this.manual();
dynamic l_s = kg_U.clamp((hxField(this.cam, 's') / l_f), 0.12, 4);
dynamic l_dx = ((l_x - this.mx()) - (this.mw / 2));
dynamic l_dy = ((l_y - this.a.top) - (this.mh / 2));
(this.cam = <String, dynamic>{'x': (hxField(this.cam, 'x') + (l_dx * (hxField(this.cam, 's') - l_s))), 'y': (hxField(this.cam, 'y') + (l_dy * (hxField(this.cam, 's') - l_s))), 's': l_s});
(this.dirty = true);
(this.laid = false); }
  dynamic grabs() { return true; }
  dynamic wheelZoom(dynamic l_x, dynamic l_y) { if (((l_y < this.deckY) && (l_x >= this.mx()))) { return (l_x < (this.mx() + this.mw)); } else { return false; } }
  dynamic key(dynamic l_k) { if ((l_k == 'ArrowRight')) { { (this.playing = false);
this.go((this.idx + 1), null); } } else { if ((l_k == 'ArrowLeft')) { { (this.playing = false);
this.go((this.idx - 1), null); } } else { if ((l_k == ' ')) { { (this.playing = !(this.playing == true));
(this.pt = 0); } } else { if ((l_k == '+')) { this.tool('i'); } else { if ((l_k == '-')) { this.tool('o'); } else { if ((l_k == '0')) { this.tool('f'); } else { return super.key(l_k); } } } } } }
return true; }
  void nw_kg_Atlas(dynamic l_a) { nw_kg_Doc(l_a); }
}
class kg_Bank {
  static dynamic extra(dynamic l_a) { return l_a.json('extra'); }
  static dynamic local(dynamic l_a) { if ((l_a.lg == 'en')) { return null; } else { return l_a.json('local'); } }
  static dynamic riddles(dynamic l_a) { dynamic l_l = l_a.json('riddles');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_r = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_r, 'wrong1') == null)) { HxArr.push(l_g, hxField(l_r, 'answer')); } } }
dynamic l_h = l_g;
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_r__1 = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_r__1, 'wrong1') != null)) { HxArr.push(l_g__2, l_r__1); } else { { dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_h.length)) { dynamic l_x = hxGet(l_h, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((l_x != hxField(l_r__1, 'answer'))) { HxArr.push(l_g__4, l_x); } } }
dynamic l_w = kg_U.shuffle(l_g__4);
dynamic l_o = <String, dynamic>{'answer': hxField(l_r__1, 'answer'), 'clues': hxField(l_r__1, 'clues'), 'level': hxField(l_r__1, 'level'), 'wrong1': hxGet(l_w, 0), 'wrong2': hxGet(l_w, 1)};
HxArr.push(l_g__2, l_o); } } } }
return l_g__2; }
  static dynamic themes(dynamic l_a) { dynamic l_l = kg_Bank.local(l_a);
if ((((l_l != null) && (hxField(l_l, 'themes') != null)) && (hxField(l_l, 'themes').length > 0))) { return hxField(l_l, 'themes'); } else { return l_a.json('words'); } }
  static dynamic split(dynamic l_a, dynamic l_t) { (l_t = HxStringTools.trim(l_t));
if ((l_a.lg != 'zh')) { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = HxEReg('\\s+', 'g').split(l_t);
while ((l_g__1 < l_g__2.length)) { dynamic l_w = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((l_w != '')) { HxArr.push(l_g, l_w); } } }
return l_g; } }
dynamic l_l = kg_U.letters(HxStringTools.replace(l_t, ' ', ''));
dynamic l_o = <dynamic>[];
dynamic l_c = '';
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_x = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((HxStr.indexOf('，。；：！？、,.;:!?', l_x, null) >= 0)) { { (l_c = hxAdd(l_c, l_x));
HxArr.push(l_o, l_c);
(l_c = '');
continue; } }
(l_c = hxAdd(l_c, l_x));
if ((kg_U.letters(l_c).length >= 2)) { { HxArr.push(l_o, l_c);
(l_c = ''); } } } }
if ((l_c != '')) { HxArr.push(l_o, l_c); }
dynamic l_j = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_o.length)) { dynamic l_x__1 = hxGet(l_o, l_g__4);
(l_g__4 = l_g__4 + 1);
if (((l_j.length > 0) && (HxStr.indexOf('，。；：！？、,.;:!?', l_x__1, null) >= 0))) { (hxSet(l_j, (l_j.length - 1), hxAdd(hxGet(l_j, (l_j.length - 1)), l_x__1))); } else { HxArr.push(l_j, l_x__1); } } }
return l_j; }
  static dynamic questions(dynamic l_a, dynamic l_level, dynamic l_cat) { dynamic l_all = hxField(kg_Bank.extra(l_a), 'questions');
dynamic l_mx = ((l_level == 'easy') ? 1 : ((l_level == 'medium') ? 2 : 3));
dynamic l_o = <dynamic>[];
dynamic l_put; l_put = (dynamic l_q) { dynamic l_an = hxField(l_q, 'a');
dynamic l_o__1 = l_o;
dynamic l_put__1 = l_a.T(hxField(l_q, 'q'), null);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_an.length)) { dynamic l_x = hxGet(l_an, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, l_a.T(l_x, null)); } }
HxArr.push(l_o__1, <String, dynamic>{'q': l_put__1, 'a': l_g}); };
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_all.length)) { dynamic l_q__1 = hxGet(l_all, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_lv = ((hxField(l_q__1, 'lvl') == null) ? 1 : hxField(l_q__1, 'lvl'));
if (((l_lv <= l_mx) && ((l_cat == 'mixed') || (hxField(l_q__1, 'cat') == l_cat)))) { l_put(l_q__1); } } }
if ((l_o.length < 11)) { { dynamic l_g__3 = 0;
while ((l_g__3 < l_all.length)) { dynamic l_q__2 = hxGet(l_all, l_g__3);
(l_g__3 = l_g__3 + 1);
if (((l_cat == 'mixed') || (hxField(l_q__2, 'cat') == l_cat))) { l_put(l_q__2); } } } }
if ((l_level != 'easy')) { { dynamic l_r = kg_Bank.riddles(l_a);
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_r.length)) { dynamic l_x__1 = hxGet(l_r, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_s = (HxStr.indexOf(HxStd.string(hxField(l_x__1, 'answer')), 'Saint', null) == 0);
if (((l_cat == 'mixed') || ((l_cat == 'church') && (l_s == true)))) { { dynamic l_c = hxField(l_x__1, 'clues');
dynamic l_o__2 = l_o;
dynamic l_tmp = hxAdd(l_a.T('Who am I?', null), ' ');
dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_c.length)) { dynamic l_k = hxGet(l_c, l_g__6);
(l_g__6 = l_g__6 + 1);
HxArr.push(l_g__5, l_a.T(l_k, null)); } }
HxArr.push(l_o__2, <String, dynamic>{'q': hxAdd(l_tmp, HxArr.join(l_g__5, ' ')), 'a': <dynamic>[l_a.T(hxField(l_x__1, 'answer'), null), l_a.T(hxField(l_x__1, 'wrong1'), null), l_a.T(hxField(l_x__1, 'wrong2'), null)]}); } } } } } }
return kg_U.shuffle(l_o); }
}
class kg_Rules {
  dynamic init(dynamic l_n) { return null; }
  dynamic turn(dynamic l_s) { return 0; }
  dynamic legal(dynamic l_s) { return <dynamic>[]; }
  dynamic apply(dynamic l_s, dynamic l_m) { return l_s; }
  dynamic result(dynamic l_s) { return null; }
  dynamic score(dynamic l_s) { return 0; }
  dynamic order(dynamic l_s, dynamic l_m) { return l_m; }
  dynamic depth(dynamic l_l) { return 2; }
  dynamic noise(dynamic l_l) { return 0; }
  dynamic end = 0.0;
  dynamic out = false;
  dynamic nodes = 0;
  dynamic search(dynamic l_s, dynamic l_d, dynamic l_al, dynamic l_be) { if (((((this.nodes = this.nodes + 1) & 63) == 0) && (HxSys.time() > this.end))) { (this.out = true); }
if ((this.out == true)) { return 0; }
dynamic l_r = this.result(l_s);
dynamic l_me = this.turn(l_s);
if ((l_r != null)) { { if ((hxField(l_r, 'w') < 0)) { return 0; } else { if ((hxField(l_r, 'w') == l_me)) { return (100000 + l_d); } else { return ((-100000) - l_d); } } } }
if ((l_d <= 0)) { return this.score(l_s); }
dynamic l_best = -1e9;
{ dynamic l_g = 0;
dynamic l_g__1 = this.order(l_s, this.legal(l_s));
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_n = this.apply(l_s, l_m);
dynamic l_v = ((this.turn(l_n) == l_me) ? this.search(l_n, (l_d - 1), l_al, l_be) : (-this.search(l_n, (l_d - 1), (-l_be), (-l_al))));
if ((this.out == true)) { return 0; }
if ((l_v > l_best)) { (l_best = l_v); }
if ((l_best > l_al)) { (l_al = l_best); }
if ((l_al >= l_be)) { break; } } }
if ((l_best < -9e8)) { return 0; } else { return l_best; } }
  dynamic ai(dynamic l_s, dynamic l_l) { dynamic l_ms = this.order(l_s, kg_U.shuffle(this.legal(l_s)));
dynamic l_me = this.turn(l_s);
if ((l_ms.length == 0)) { return null; }
if ((l_ms.length == 1)) { return hxGet(l_ms, 0); }
(this.end = (HxSys.time() + 1.6));
dynamic l_pick = hxGet(l_ms, 0);
dynamic l_nz = this.noise(l_l);
(this.nodes = 0);
(this.out = false);
{ dynamic l_g = 1;
dynamic l_g__1 = (this.depth(l_l) + 1);
while ((l_g < l_g__1)) { dynamic l_d = hxPost(l_g, l_g = l_g + 1);
dynamic l_best = -1e9;
dynamic l_bm = l_pick;
dynamic l_vals = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_ms.length)) { dynamic l_m = hxGet(l_ms, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_n = this.apply(l_s, l_m);
dynamic l_v = ((this.turn(l_n) == l_me) ? this.search(l_n, (l_d - 1), l_best, 1e9) : (-this.search(l_n, (l_d - 1), -1e9, ((l_nz > 0) ? 1e9 : (-l_best)))));
if ((this.out == true)) { break; }
if ((l_nz > 0)) { (l_v = (l_v + ((kg_U.rnd() - 0.5) * l_nz))); }
HxArr.push(l_vals, <String, dynamic>{'m': l_m, 'v': l_v});
if ((l_v > l_best)) { { (l_best = l_v);
(l_bm = l_m); } } } }
if ((this.out == true)) { break; }
(l_pick = l_bm);
if ((l_best > 90000)) { break; }
if ((l_nz == 0)) { { HxArr.sort(l_vals, (dynamic l_a, dynamic l_b) { if ((hxField(l_a, 'v') < hxField(l_b, 'v'))) { return 1; } else { if ((hxField(l_a, 'v') > hxField(l_b, 'v'))) { return (-1); } else { return 0; } } });
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_vals.length)) { dynamic l_x = hxGet(l_vals, l_g__4);
(l_g__4 = l_g__4 + 1);
HxArr.push(l_g__3, hxField(l_x, 'm')); } }
(l_ms = l_g__3); } } } }
return l_pick; }
  void nw_kg_Rules() {  }
}
class kg_C4R extends kg_Rules {
  static dynamic LINES = kg_C4R.mk();
  static dynamic mk() { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 6)) { dynamic l_r = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_g__1 = 0;
while ((l_g__1 < 7)) { dynamic l_c = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
{ { dynamic l_d_0 = 0;
dynamic l_d_1 = 1;
dynamic l_e = (l_r + (l_d_0 * 3));
dynamic l_f = (l_c + (l_d_1 * 3));
if ((((l_e < 6) && (l_f >= 0)) && (l_f < 7))) { { dynamic l_g__2 = <dynamic>[];
{ HxArr.push(l_g__2, ((((l_r + (l_d_0 * 0)) * 7) + l_c) + (l_d_1 * 0)));
HxArr.push(l_g__2, ((((l_r + l_d_0) * 7) + l_c) + l_d_1));
HxArr.push(l_g__2, ((((l_r + (l_d_0 * 2)) * 7) + l_c) + (l_d_1 * 2)));
HxArr.push(l_g__2, ((((l_r + (l_d_0 * 3)) * 7) + l_c) + (l_d_1 * 3))); }
HxArr.push(l_o, l_g__2); } } }
{ dynamic l_d_0__1 = 1;
dynamic l_d_1__1 = 0;
dynamic l_e__1 = (l_r + (l_d_0__1 * 3));
dynamic l_f__1 = (l_c + (l_d_1__1 * 3));
if ((((l_e__1 < 6) && (l_f__1 >= 0)) && (l_f__1 < 7))) { { dynamic l_g__3 = <dynamic>[];
{ HxArr.push(l_g__3, ((((l_r + (l_d_0__1 * 0)) * 7) + l_c) + (l_d_1__1 * 0)));
HxArr.push(l_g__3, ((((l_r + l_d_0__1) * 7) + l_c) + l_d_1__1));
HxArr.push(l_g__3, ((((l_r + (l_d_0__1 * 2)) * 7) + l_c) + (l_d_1__1 * 2)));
HxArr.push(l_g__3, ((((l_r + (l_d_0__1 * 3)) * 7) + l_c) + (l_d_1__1 * 3))); }
HxArr.push(l_o, l_g__3); } } }
{ dynamic l_d_0__2 = 1;
dynamic l_d_1__2 = 1;
dynamic l_e__2 = (l_r + (l_d_0__2 * 3));
dynamic l_f__2 = (l_c + (l_d_1__2 * 3));
if ((((l_e__2 < 6) && (l_f__2 >= 0)) && (l_f__2 < 7))) { { dynamic l_g__4 = <dynamic>[];
{ HxArr.push(l_g__4, ((((l_r + (l_d_0__2 * 0)) * 7) + l_c) + (l_d_1__2 * 0)));
HxArr.push(l_g__4, ((((l_r + l_d_0__2) * 7) + l_c) + l_d_1__2));
HxArr.push(l_g__4, ((((l_r + (l_d_0__2 * 2)) * 7) + l_c) + (l_d_1__2 * 2)));
HxArr.push(l_g__4, ((((l_r + (l_d_0__2 * 3)) * 7) + l_c) + (l_d_1__2 * 3))); }
HxArr.push(l_o, l_g__4); } } }
{ dynamic l_d_0__3 = 1;
dynamic l_d_1__3 = (-1);
dynamic l_e__3 = (l_r + (l_d_0__3 * 3));
dynamic l_f__3 = (l_c + (l_d_1__3 * 3));
if ((((l_e__3 < 6) && (l_f__3 >= 0)) && (l_f__3 < 7))) { { dynamic l_g__5 = <dynamic>[];
{ HxArr.push(l_g__5, ((((l_r + (l_d_0__3 * 0)) * 7) + l_c) + (l_d_1__3 * 0)));
HxArr.push(l_g__5, ((((l_r + l_d_0__3) * 7) + l_c) + l_d_1__3));
HxArr.push(l_g__5, ((((l_r + (l_d_0__3 * 2)) * 7) + l_c) + (l_d_1__3 * 2)));
HxArr.push(l_g__5, ((((l_r + (l_d_0__3 * 3)) * 7) + l_c) + (l_d_1__3 * 3))); }
HxArr.push(l_o, l_g__5); } } } } } } } }
return l_o; }
  static dynamic floor(dynamic l_b, dynamic l_c) { dynamic l_r = 5;
while (((l_r >= 0) && (hxGet(l_b, ((l_r * 7) + l_c)) != 0))) { (l_r = l_r - 1); }
return l_r; }
  static dynamic line(dynamic l_b) { { dynamic l_g = 0;
dynamic l_g__1 = kg_C4R.LINES;
while ((l_g < l_g__1.length)) { dynamic l_l = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_v = hxGet(l_b, hxGet(l_l, 0));
if (((((l_v != 0) && (l_v == hxGet(l_b, hxGet(l_l, 1)))) && (l_v == hxGet(l_b, hxGet(l_l, 2)))) && (l_v == hxGet(l_b, hxGet(l_l, 3))))) { return l_l; } } }
return null; }
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 42)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, 0); } }
return <String, dynamic>{'b': l_g, 't': 0, 'last': (-1)}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic legal(dynamic l_s) { dynamic l_g = <dynamic>[];
{ { dynamic l_c = 3;
if ((hxGet(hxField(l_s, 'b'), l_c) == 0)) { HxArr.push(l_g, l_c); } }
{ dynamic l_c__1 = 2;
if ((hxGet(hxField(l_s, 'b'), l_c__1) == 0)) { HxArr.push(l_g, l_c__1); } }
{ dynamic l_c__2 = 4;
if ((hxGet(hxField(l_s, 'b'), l_c__2) == 0)) { HxArr.push(l_g, l_c__2); } }
{ dynamic l_c__3 = 1;
if ((hxGet(hxField(l_s, 'b'), l_c__3) == 0)) { HxArr.push(l_g, l_c__3); } }
{ dynamic l_c__4 = 5;
if ((hxGet(hxField(l_s, 'b'), l_c__4) == 0)) { HxArr.push(l_g, l_c__4); } }
{ dynamic l_c__5 = 0;
if ((hxGet(hxField(l_s, 'b'), l_c__5) == 0)) { HxArr.push(l_g, l_c__5); } }
{ dynamic l_c__6 = 6;
if ((hxGet(hxField(l_s, 'b'), l_c__6) == 0)) { HxArr.push(l_g, l_c__6); } } }
return l_g; }
  dynamic order(dynamic l_s, dynamic l_m) { dynamic l_o = HxArr.copy(l_m);
HxArr.sort(l_o, (dynamic l_a, dynamic l_b) { dynamic l_x = ((l_a > 3) ? (l_a - 3) : (3 - l_a));
dynamic l_y = ((l_b > 3) ? (l_b - 3) : (3 - l_b));
return (l_x - l_y); });
return l_o; }
  dynamic apply(dynamic l_s, dynamic l_c) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
dynamic l_r = kg_C4R.floor(l_b, l_c);
if ((l_r < 0)) { return l_s; }
(hxSet(l_b, ((l_r * 7) + l_c), (hxField(l_s, 't') + 1)));
return <String, dynamic>{'b': l_b, 't': (1 - hxField(l_s, 't')), 'last': ((l_r * 7) + l_c)}; }
  dynamic result(dynamic l_s) { dynamic l_k = hxField(l_s, 'last');
if ((l_k < 0)) { return null; }
dynamic l_b = hxField(l_s, 'b');
dynamic l_v = hxGet(l_b, l_k);
dynamic l_r = hxInt((l_k / 7));
dynamic l_c = hxMod(l_k, 7);
{ dynamic l_g = 0;
dynamic l_g__1 = <dynamic>[<dynamic>[0, 1], <dynamic>[1, 0], <dynamic>[1, 1], <dynamic>[1, (-1)]];
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_n = 1;
{ { dynamic l_g__2 = (-1);
dynamic l_y = (l_r + (hxGet(l_d, 0) * l_g__2));
dynamic l_x = (l_c + (hxGet(l_d, 1) * l_g__2));
while ((((((l_y >= 0) && (l_y < 6)) && (l_x >= 0)) && (l_x < 7)) && (hxGet(l_b, ((l_y * 7) + l_x)) == l_v))) { (l_n = l_n + 1);
(l_y = (l_y + (hxGet(l_d, 0) * l_g__2)));
(l_x = (l_x + (hxGet(l_d, 1) * l_g__2))); } }
{ dynamic l_g__3 = 1;
dynamic l_y__1 = (l_r + (hxGet(l_d, 0) * l_g__3));
dynamic l_x__1 = (l_c + (hxGet(l_d, 1) * l_g__3));
while ((((((l_y__1 >= 0) && (l_y__1 < 6)) && (l_x__1 >= 0)) && (l_x__1 < 7)) && (hxGet(l_b, ((l_y__1 * 7) + l_x__1)) == l_v))) { (l_n = l_n + 1);
(l_y__1 = (l_y__1 + (hxGet(l_d, 0) * l_g__3)));
(l_x__1 = (l_x__1 + (hxGet(l_d, 1) * l_g__3))); } } }
if ((l_n >= 4)) { return <String, dynamic>{'w': (l_v - 1), 'text': null}; } } }
{ if ((hxGet(l_b, 0) == 0)) { return null; }
if ((hxGet(l_b, 1) == 0)) { return null; }
if ((hxGet(l_b, 2) == 0)) { return null; }
if ((hxGet(l_b, 3) == 0)) { return null; }
if ((hxGet(l_b, 4) == 0)) { return null; }
if ((hxGet(l_b, 5) == 0)) { return null; }
if ((hxGet(l_b, 6) == 0)) { return null; } }
return <String, dynamic>{'w': (-1), 'text': null}; }
  dynamic score(dynamic l_s) { dynamic l_me = (hxField(l_s, 't') + 1);
dynamic l_b = hxField(l_s, 'b');
dynamic l_sc = 0;
{ { dynamic l_v = hxGet(l_b, 3);
if ((l_v != 0)) { (l_sc = (l_sc + ((l_v == l_me) ? 3 : (-3)))); } }
{ dynamic l_v__1 = hxGet(l_b, 10);
if ((l_v__1 != 0)) { (l_sc = (l_sc + ((l_v__1 == l_me) ? 3 : (-3)))); } }
{ dynamic l_v__2 = hxGet(l_b, 17);
if ((l_v__2 != 0)) { (l_sc = (l_sc + ((l_v__2 == l_me) ? 3 : (-3)))); } }
{ dynamic l_v__3 = hxGet(l_b, 24);
if ((l_v__3 != 0)) { (l_sc = (l_sc + ((l_v__3 == l_me) ? 3 : (-3)))); } }
{ dynamic l_v__4 = hxGet(l_b, 31);
if ((l_v__4 != 0)) { (l_sc = (l_sc + ((l_v__4 == l_me) ? 3 : (-3)))); } }
{ dynamic l_v__5 = hxGet(l_b, 38);
if ((l_v__5 != 0)) { (l_sc = (l_sc + ((l_v__5 == l_me) ? 3 : (-3)))); } } }
{ dynamic l_g = 0;
dynamic l_g__1 = kg_C4R.LINES;
while ((l_g < l_g__1.length)) { dynamic l_l = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_m = 0;
dynamic l_h = 0;
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_l.length)) { dynamic l_i = hxGet(l_l, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_v__6 = hxGet(l_b, l_i);
if ((l_v__6 == l_me)) { (l_m = l_m + 1); } else { if ((l_v__6 != 0)) { (l_h = l_h + 1); } } } }
if (((l_m > 0) && (l_h > 0))) { continue; }
(l_sc = (l_sc + ((l_m == 3) ? 6 : ((l_m == 2) ? 2 : 0))));
(l_sc = (l_sc - ((l_h == 3) ? 8 : ((l_h == 2) ? 2 : 0)))); } }
return l_sc; }
  dynamic depth(dynamic l_l) { if ((l_l == 'easy')) { return 2; } else { if ((l_l == 'medium')) { return 4; } else { return 8; } } }
  dynamic noise(dynamic l_l) { if ((l_l == 'easy')) { return 30; } else { if ((l_l == 'medium')) { return 4; } else { return 0; } } }
  void nw_kg_C4R() { nw_kg_Rules(); }
}
class kg_Duo extends kg_Game {
  dynamic r;
  dynamic s;
  dynamic mode = '';
  dynamic sides;
  dynamic ss = <dynamic>[0, 1];
  dynamic seat = 0;
  dynamic n = 1;
  dynamic tally = <dynamic>[0, 0, 0];
  dynamic net;
  dynamic sess;
  dynamic friendIn = true;
  dynamic thinking;
  dynamic chosen;
  dynamic waitT = 0.0;
  dynamic delay = 0.45;
  dynamic flips = false;
  dynamic tap = 'tap';
  dynamic gid;
  dynamic msg = '';
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic bw = 0.0;
  dynamic bh = 0.0;
  dynamic ratio = 1.0;
  dynamic bg0 = (-13738418);
  dynamic bg1 = (-15321038);
  dynamic start() { (this.s = this.r.init(1));
this.setup(); }
  dynamic setup() { dynamic l_gthis = this;
(this.mode = '');
this.net.stop();
(this.over = false);
(this.s = this.r.init(1));
(this.n = 1);
(this.ss = <dynamic>[0, 1]);
this.fresh();
this.a.show(hxField(this.a.def, 'icon'), this.a.T(hxField(this.a.def, 'name'), null), this.a.T(kg_Texts.about.get(this.gid), null), <dynamic>[<String, dynamic>{'t': hxAdd('💻 ', this.a.T('Against the computer', null)), 'f': () { l_gthis.begin('cpu', null); }, 'main': true}, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('2 players, one phone', null)), 'f': () { l_gthis.begin('local', null); }, 'main': false}, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': this.online, 'main': false}, <String, dynamic>{'t': hxAdd('📖 ', this.a.T('How to play', null)), 'f': this.rulesCard, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic rulesCard() { this.a.show('📖', this.a.T('How to play', null), this.a.T(kg_Texts.rules.get(this.gid), null), <dynamic>[<String, dynamic>{'t': this.a.T('Back', null), 'f': this.setup, 'main': true}], this.setup, null); }
  dynamic online() { dynamic l_gthis = this;
this.net.choose(this.gid, () { return l_gthis.wrap(); }, (dynamic l_x, [dynamic l_d]) { (l_gthis.sess = l_x);
(l_gthis.seat = hxField(l_x, 'seat'));
l_gthis.begin('net', l_d); }, this.setup); }
  dynamic wrap() { return <String, dynamic>{'g': this.s, 'n': this.n, 'ss': this.ss, 'tally': this.tally}; }
  dynamic begin(dynamic l_m, [dynamic l_d]) { this.a.shut();
(this.mode = l_m);
(this.over = false);
if ((l_m != 'net')) { { (this.s = this.r.init(1));
(this.friendIn = true); } } else { { this.take(hxField(l_d, 'state'));
(this.friendIn = kg_Net.sat(l_d, 1));
this.net.watch(this.sess, this.news);
if (!(this.friendIn == true)) { this.code(); } } }
this.fresh();
this.next(); }
  dynamic take(dynamic l_w) { if (((l_w == null) || (hxField(l_w, 'g') == null))) { return null; }
(this.s = hxField(l_w, 'g'));
(this.n = ((hxField(l_w, 'n') == null) ? 1 : hxField(l_w, 'n')));
if ((hxField(l_w, 'ss') != null)) { (this.ss = hxField(l_w, 'ss')); }
if ((hxField(l_w, 'tally') != null)) { (this.tally = hxField(l_w, 'tally')); } }
  dynamic code() { dynamic l_gthis = this;
this.a.show('🌐', kg_Net.two(hxField(this.sess, 'code')), hxAdd(hxAdd(this.a.T('Your friend opens this game, chooses "Play with a friend", and types the code. Or send them the link.', null), '\n\n'), this.a.T('Waiting for your friend to join…', null)), <dynamic>[<String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share(l_gthis.gid, hxField(l_gthis.sess, 'code')); }, 'main': true}, <String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': false}], this.a.shut, null); }
  dynamic news(dynamic l_d, dynamic l_same) { if ((l_d == null)) { { this.a.say(this.a.T('This online game has ended.', null), 5);
return null; } }
dynamic l_was = this.friendIn;
(this.friendIn = kg_Net.sat(l_d, 1));
if (((this.friendIn == true) && !(l_was == true))) { { this.a.sound('bell', null);
this.a.shut(); } }
if ((l_same == true)) { { this.a.touch();
return null; } }
dynamic l_mine = (this.r.turn(this.s) == hxGet(this.ss, this.seat));
dynamic l_on = hxField(hxField(l_d, 'state'), 'n');
if ((l_on != this.n)) { { (this.over = false);
(this.a.card = null); } }
this.take(hxField(l_d, 'state'));
this.fresh();
this.a.touch();
dynamic l_e = this.r.result(this.s);
if (((l_e != null) && !(this.over == true))) { { this.finish(l_e);
return null; } }
if (((!(l_mine == true) && (this.r.turn(this.s) == hxGet(this.ss, this.seat))) && !(this.over == true))) { this.a.sound('bell', null); } }
  dynamic fresh() {  }
  dynamic moved(dynamic l_was, dynamic l_m) {  }
  dynamic busy() { return false; }
  dynamic mySide() { if ((this.mode == 'net')) { return hxGet(this.ss, this.seat); } else { if ((this.mode == 'cpu')) { return 0; } else { return this.r.turn(this.s); } } }
  dynamic flip() { if (((this.flips == true) && (this.mode == 'net'))) { return (hxGet(this.ss, this.seat) == 1); } else { return false; } }
  dynamic can() { if (((((((this.mode != '') && !(this.over == true)) && (this.a.card == null)) && (this.thinking == null)) && !(this.busy() == true)) && (this.friendIn == true))) { { if ((this.mode != 'local')) { return (this.r.turn(this.s) == this.mySide()); } else { return true; } } } else { return false; } }
  dynamic play(dynamic l_m) { dynamic l_gthis = this;
if (!(this.can() == true)) { return null; }
this.go(l_m);
if ((this.mode == 'net')) { this.net.put(this.sess, this.wrap(), () {  }, (dynamic l_d) { l_gthis.take(hxField(l_d, 'state'));
l_gthis.fresh(); }, (dynamic l_w) { l_gthis.a.say(l_w, 5); }); }
this.next(); }
  dynamic go(dynamic l_m) { dynamic l_was = this.s;
(this.s = this.r.apply(this.s, l_m));
this.a.sound(this.tap, null);
(this.msg = '');
this.fresh();
this.moved(l_was, l_m);
this.a.touch(); }
  dynamic next() { dynamic l_gthis = this;
dynamic l_e = this.r.result(this.s);
if ((l_e != null)) { { this.finish(l_e);
return null; } }
if (((this.mode == 'cpu') && (this.r.turn(this.s) == 1))) { { dynamic l_st = this.s;
dynamic l_lv = this.a.level;
(this.waitT = this.delay);
(this.thinking = (kg_Job()..nw_kg_Job(() { (l_gthis.chosen = l_gthis.r.ai(l_st, l_lv)); })));
this.p.job(this.thinking); } } }
  dynamic idle(dynamic l_dt) { this.net.step(l_dt); }
  dynamic step(dynamic l_dt) { if ((this.thinking != null)) { { (this.waitT = (this.waitT - l_dt));
if ((((this.thinking.done == true) && (this.waitT <= 0)) && !(this.busy() == true))) { { (this.thinking = null);
dynamic l_m = this.chosen;
if ((l_m != null)) { { this.go(l_m);
this.next(); } } } }
return true; } }
return this.busy(); }
  dynamic name(dynamic l_x) { if ((this.mode == 'cpu')) { return this.a.T(((l_x == 0) ? 'You' : 'Computer'), null); } else { if ((this.mode == 'net')) { { if ((l_x == hxGet(this.ss, this.seat))) { return this.a.T('You', null); } else { return this.net.friend(); } } } else { return this.a.T(hxGet(this.sides, l_x), null); } } }
  dynamic finish(dynamic l_e) { dynamic l_gthis = this;
(this.over = true);
dynamic l_tmp = ((hxField(l_e, 'w') < 0) ? 2 : hxField(l_e, 'w'));
hxPost(hxGet(this.tally, l_tmp), hxSet(this.tally, l_tmp, hxGet(this.tally, l_tmp) + 1));
dynamic l_t = <dynamic>[];
dynamic l_good = <dynamic>[false];
if ((hxField(l_e, 'w') < 0)) { (hxSet(l_t, 0, this.a.T('A draw! Well played.', null))); } else { if ((this.mode == 'cpu')) { { (hxSet(l_good, 0, (hxField(l_e, 'w') == 0)));
(hxSet(l_t, 0, this.a.T(((hxGet(l_good, 0) == true) ? 'You won the game!' : 'The computer won this time. Well played!'), null))); } } else { if ((this.mode == 'net')) { { (hxSet(l_good, 0, (hxField(l_e, 'w') == hxGet(this.ss, this.seat))));
(hxSet(l_t, 0, this.a.T(((hxGet(l_good, 0) == true) ? 'You won the game!' : 'Your friend won this time. Well played!'), null))); } } else { { (hxSet(l_good, 0, true));
(hxSet(l_t, 0, hxAdd(hxAdd(this.a.T(hxGet(this.sides, hxField(l_e, 'w')), null), ' '), this.a.T('wins the game!', null)))); } } } }
this.a.sound(((hxGet(l_good, 0) == true) ? 'success' : ((hxField(l_e, 'w') < 0) ? 'good' : 'sad')), null);
if ((hxGet(l_good, 0) == true)) { this.a.confetti(); }
dynamic l_nw = (((this.mode == 'cpu') && (hxGet(l_good, 0) == true)) && (this.a.award() == true));
this.a.after(1.3, () { l_gthis.a.show(((hxField(l_e, 'w') < 0) ? '🤝' : ((hxGet(l_good, 0) == true) ? '🎉' : '🙂')), hxGet(l_t, 0), hxAdd(((hxField(l_e, 'text') == null) ? '' : hxField(l_e, 'text')), ((l_nw == true) ? hxAdd('\n', l_gthis.a.T('You earned a new trophy!', null)) : '')), <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Play again', null), 'f': l_gthis.rematch, 'main': true}, <String, dynamic>{'t': l_gthis.a.T('Choose again', null), 'f': l_gthis.setup, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', l_gthis.a.T('All games', null)), 'f': l_gthis.a.quit, 'main': false}], l_gthis.a.shut, null); }); }
  dynamic rematch() { dynamic l_gthis = this;
this.a.shut();
hxPost(this.n, this.n = this.n + 1);
if ((this.mode == 'net')) { (this.ss = <dynamic>[hxGet(this.ss, 1), hxGet(this.ss, 0)]); }
(this.s = this.r.init(this.n));
(this.over = false);
this.fresh();
if ((this.mode == 'net')) { this.net.put(this.sess, this.wrap(), () {  }, (dynamic l_d) { l_gthis.take(hxField(l_d, 'state'));
l_gthis.fresh(); }, (dynamic l_w) { l_gthis.a.say(l_w, 5); }); }
this.next(); }
  dynamic leave() { this.net.stop(); }
  dynamic help() { return this.a.T(kg_Texts.rules.get(this.gid), null); }
  dynamic menu() { dynamic l_o = <dynamic>[<String, dynamic>{'t': hxAdd('↩ ', this.a.T('Choose again', null)), 'f': this.setup}];
if ((this.mode == 'net')) { HxArr.push(l_o, <String, dynamic>{'t': hxAdd('🌐 ', kg_Net.two(hxField(this.sess, 'code'))), 'f': this.code}); }
return l_o; }
  dynamic status() { if ((this.mode == '')) { return ''; }
if ((this.msg != '')) { return this.msg; }
if ((this.over == true)) { return ''; }
if (((this.mode == 'net') && !(this.friendIn == true))) { return this.a.T('Waiting for your friend to join…', null); }
dynamic l_t = this.r.turn(this.s);
if ((this.mode == 'cpu')) { return this.a.T(((l_t == 0) ? 'Your move.' : 'The computer is thinking…'), null); } else { if ((this.mode == 'net')) { return this.a.T(((l_t == hxGet(this.ss, this.seat)) ? 'Your move.' : 'Waiting for your friend’s move…'), null); } else { return hxAdd(hxAdd(this.a.T(hxGet(this.sides, l_t), null), ': '), this.a.T('your move.', null)); } } }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_rr) {  }
  dynamic draw(dynamic l_w, dynamic l_h) { this.a.shade(0, 0, l_w, l_h, 0, this.bg0, this.bg1);
dynamic l_wide = (l_w > (l_h * 1.15));
dynamic l_t = this.r.turn(this.s);
dynamic l_side = ((l_wide == true) ? kg_U.min(190, (l_w * 0.24)) : 0.0);
dynamic l_tp = (this.a.top + ((l_wide == true) ? 10 : 66));
dynamic l_bt = (this.a.bottom + ((l_wide == true) ? 10 : 46));
dynamic l_aw = ((l_w - (l_side * 2)) - 20);
dynamic l_ah = ((l_h - l_tp) - l_bt);
(this.bw = kg_U.min(l_aw, (l_ah * this.ratio)));
(this.bh = (this.bw / this.ratio));
(this.bx = ((l_w - this.bw) / 2));
(this.by = (l_tp + ((l_ah - this.bh) / 2)));
{ dynamic l_g = 0;
while ((l_g < 2)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = ((this.flip() == true) ? (1 - l_k) : l_k);
dynamic l_pw = ((l_wide == true) ? (l_side - 16) : kg_U.min(150, ((l_w - 76) / 2)));
dynamic l_ph = 46.0;
dynamic l_px; if ((l_wide == true)) { { 
l_px = ((l_k == 0) ? 8 : ((l_w - l_side) + 8)); } } else { l_px = (8 + (l_k * (l_pw + 6))); }
dynamic l_py = ((l_wide == true) ? ((l_h / 2) - 23) : (this.a.top + 8));
if ((!(l_wide == true) && (this.a.rtl == true))) { (l_px = ((l_w - l_px) - l_pw)); }
dynamic l_on = ((!(this.over == true) && (this.mode != '')) && (l_t == l_x));
this.a.box(l_px, l_py, l_pw, l_ph, 14, ((l_on == true) ? (-3121) : 1442840575));
if ((l_on == true)) { this.a.edge(l_px, l_py, l_pw, l_ph, 14, (-868018), 2.5); }
dynamic l_q = ((this.a.rtl == true) ? (-1) : 1);
dynamic l_e = ((this.a.rtl == true) ? (l_px + l_pw) : l_px);
this.piece(l_x, (l_e + (l_q * 22)), (l_py + 23), 14);
this.a.txt(this.name(l_x), (l_e + (l_q * 42)), (l_py + 23), 15, ((l_on == true) ? (-14016707) : (-1)), true, (-l_q), (l_pw - 74));
this.a.txt(hxAdd('', hxGet(this.tally, l_x)), ((this.a.rtl == true) ? (l_px + 12) : ((l_px + l_pw) - 12)), (l_py + 23), 17, ((l_on == true) ? (-14016707) : (-1)), true, l_q, null); } }
this.board(this.bx, this.by, this.bw, this.bh);
dynamic l_m = this.status();
if ((l_m != '')) { { dynamic l_y = ((l_wide == true) ? ((l_h - 22) - this.a.bottom) : ((this.by + this.bh) + kg_U.max(20, ((((l_h - this.a.bottom) - this.by) - this.bh) / 2))));
if ((l_wide == true)) { { dynamic l_mw = (this.p.width(l_m, 15, true) + 30);
this.a.box(((l_w / 2) - (l_mw / 2)), (l_y - 16), l_mw, 32, 16, (-1340075984)); } }
this.a.txt(l_m, (l_w / 2), kg_U.min(l_y, ((l_h - this.a.bottom) - 20)), 16, (-1), true, 0, (l_w - 24)); } } }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) {  }
  void nw_kg_Duo(dynamic l_a, dynamic l_id, dynamic l_r, dynamic l_sides) { nw_kg_Game(l_a);
(this.gid = l_id);
(this.r = l_r);
(this.sides = l_sides);
(this.net = (kg_Net()..nw_kg_Net(l_a))); }
}
class kg_C4 extends kg_Duo {
  dynamic fall = -1.0;
  dynamic fallTo = 0;
  dynamic fallAt = 0;
  dynamic hover = (-1);
  dynamic vy = 0.0;
  dynamic moved(dynamic l_was, dynamic l_c) { (this.fallAt = hxField(this.s, 'last'));
(this.fall = 0);
(this.vy = 0);
(this.fallTo = hxInt((hxField(this.s, 'last') / 7))); }
  dynamic busy() { return (this.fall >= 0); }
  dynamic step(dynamic l_dt) { if ((this.fall >= 0)) { { (this.vy = (this.vy + (38 * l_dt)));
(this.fall = (this.fall + (this.vy * l_dt)));
if ((this.fall >= (this.fallTo + 1))) { { if ((this.vy > 5)) { { (this.fall = ((this.fallTo + 1) - 0.001));
(this.vy = ((-this.vy) * 0.28)); } } else { (this.fall = (-1)); }
this.a.sound('card', 0.6); } }
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { this.a.disc(l_cx, (l_cy + (l_r * 0.08)), l_r, ((l_x == 0) ? (-5211630) : (-14856320)));
this.p.begin();
this.p.arc(l_cx, l_cy, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, (l_cx - (l_r * 0.35)), (l_cy - (l_r * 0.4)), (l_r * 1.6), 0, ((l_x == 0) ? <dynamic>[(-8054), (-1462738)] : <dynamic>[(-8537618), (-13800018)]), <dynamic>[0, 1], false);
this.a.ring(l_cx, l_cy, (l_r * 0.86), ((l_x == 0) ? (-2001700334) : (-2012070296)), (l_r * 0.07));
if ((l_x == 0)) { { this.a.oval(l_cx, (l_cy + (l_r * 0.08)), (l_r * 0.58), (l_r * 0.38), (-6660326));
this.a.oval(l_cx, l_cy, (l_r * 0.58), (l_r * 0.36), (-2584008));
{ this.a.seg(((l_cx + (((-1) * l_r) * 0.24)) - (l_r * 0.07)), (l_cy - (l_r * 0.2)), ((l_cx + (((-1) * l_r) * 0.24)) + (l_r * 0.07)), (l_cy + (l_r * 0.1)), (-269656), (l_r * 0.08));
this.a.seg(((l_cx + ((0 * l_r) * 0.24)) - (l_r * 0.07)), (l_cy - (l_r * 0.2)), ((l_cx + ((0 * l_r) * 0.24)) + (l_r * 0.07)), (l_cy + (l_r * 0.1)), (-269656), (l_r * 0.08));
this.a.seg(((l_cx + (l_r * 0.24)) - (l_r * 0.07)), (l_cy - (l_r * 0.2)), ((l_cx + (l_r * 0.24)) + (l_r * 0.07)), (l_cy + (l_r * 0.1)), (-269656), (l_r * 0.08)); } } } else { { this.p.begin();
this.p.to((l_cx - (l_r * 0.62)), l_cy);
this.p.quad((l_cx - (l_r * 0.1)), (l_cy - (l_r * 0.55)), (l_cx + (l_r * 0.36)), l_cy);
this.p.quad((l_cx - (l_r * 0.1)), (l_cy + (l_r * 0.55)), (l_cx - (l_r * 0.62)), l_cy);
this.p.close();
this.p.fill((-1379073), false);
this.a.poly(<dynamic>[(l_cx + (l_r * 0.28)), l_cy, (l_cx + (l_r * 0.66)), (l_cy - (l_r * 0.3)), (l_cx + (l_r * 0.58)), l_cy, (l_cx + (l_r * 0.66)), (l_cy + (l_r * 0.3))], (-1379073));
this.a.disc((l_cx - (l_r * 0.36)), (l_cy - (l_r * 0.08)), (l_r * 0.08), (-15581592)); } } }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_q = (l_w / 7);
dynamic l_top = (l_y + l_q);
if ((((this.can() == true) && (this.hover >= 0)) && (this.hover < 7))) { this.piece(hxField(this.s, 't'), (l_x + (l_q * (this.hover + 0.5))), (l_y + (l_q * 0.48)), (l_q * 0.4)); }
this.p.save();
this.p.begin();
this.p.round(l_x, (l_y - l_q), l_w, (l_h + l_q), 0);
this.p.clip(false);
{ dynamic l_g = 0;
while ((l_g < 42)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(hxField(this.s, 'b'), l_i) != 0)) { { dynamic l_r = hxInt((l_i / 7));
dynamic l_c = hxMod(l_i, 7);
dynamic l_yy = (((this.fall >= 0) && (l_i == this.fallAt)) ? (l_y + (l_q * (this.fall + 0.5))) : (l_top + (l_q * (l_r + 0.5))));
this.piece((hxGet(hxField(this.s, 'b'), l_i) - 1), (l_x + (l_q * (l_c + 0.5))), l_yy, (l_q * 0.42)); } } } }
this.p.restore();
this.p.begin();
this.p.round((l_x - 6), (l_top - 4), (l_w + 12), ((l_q * 6) + 12), 16);
{ dynamic l_g__1 = 0;
while ((l_g__1 < 42)) { dynamic l_i__1 = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
this.p.arc((l_x + (l_q * (hxMod(l_i__1, 7) + 0.5))), (l_top + (l_q * (hxInt((l_i__1 / 7)) + 0.5))), (l_q * 0.39), (l_q * 0.39), 0, 6.283185307179586); } }
this.p.grad(false, l_x, l_top, l_x, (l_top + (l_q * 6)), <dynamic>[(-3568827), (-7711450)], <dynamic>[0, 1], true);
this.p.save();
this.p.begin();
this.p.round((l_x - 6), (l_top - 4), (l_w + 12), ((l_q * 6) + 12), 16);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 42)) { dynamic l_i__2 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
this.p.arc((l_x + (l_q * (hxMod(l_i__2, 7) + 0.5))), (l_top + (l_q * (hxInt((l_i__2 / 7)) + 0.5))), (l_q * 0.42), (l_q * 0.42), 0, 6.283185307179586); } }
this.p.clip(true);
dynamic l_k = 0;
while ((((l_k * l_q) / 4) < ((l_q * 6) + 8))) { this.a.seg((l_x - 6), ((l_top - 2) + ((l_k * l_q) / 4)), ((l_x + l_w) + 6), ((l_top - 2) + ((l_k * l_q) / 4)), ((hxMod(l_k, 2) == 0) ? 872409016 : 859840261), 2.5);
(l_k = l_k + 1); }
this.p.restore();
{ dynamic l_g__3 = 0;
while ((l_g__3 < 42)) { dynamic l_i__3 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
this.a.ring((l_x + (l_q * (hxMod(l_i__3, 7) + 0.5))), (l_top + (l_q * (hxInt((l_i__3 / 7)) + 0.5))), (l_q * 0.4), (-1436666350), (l_q * 0.05)); } }
dynamic l_l = kg_C4R.line(hxField(this.s, 'b'));
if (((l_l != null) && (this.fall < 0))) { { dynamic l_g__4 = 0;
while ((l_g__4 < l_l.length)) { dynamic l_i__4 = hxGet(l_l, l_g__4);
(l_g__4 = l_g__4 + 1);
this.a.ring((l_x + (l_q * (hxMod(l_i__4, 7) + 0.5))), (l_top + (l_q * (hxInt((l_i__4 / 7)) + 0.5))), (l_q * 0.4), (-2376), (l_q * 0.09)); } } } else { if (((hxField(this.s, 'last') >= 0) && (this.fall < 0))) { this.a.ring((l_x + (l_q * (hxMod(hxField(this.s, 'last'), 7) + 0.5))), (l_top + (l_q * (hxInt((hxField(this.s, 'last') / 7)) + 0.5))), (l_q * 0.4), (-855638017), (l_q * 0.04)); } } }
  dynamic col(dynamic l_x) { dynamic l_c = HxMath.floor(((l_x - this.bx) / (this.bw / 7)));
if (((l_c < 0) || (l_c > 6))) { return (-1); } else { return l_c; } }
  dynamic down(dynamic l_x, dynamic l_y) { (this.hover = this.col(l_x)); }
  dynamic move(dynamic l_x, dynamic l_y) { (this.hover = this.col(l_x)); }
  dynamic up(dynamic l_x, dynamic l_y) { dynamic l_c = this.col(l_x);
(this.hover = (-1));
if ((((l_c >= 0) && (l_y > (this.by - 20))) && (hxGet(hxField(this.s, 'b'), l_c) == 0))) { this.play(l_c); } }
  dynamic key(dynamic l_k) { if ((l_k == 'ArrowLeft')) { (this.hover = ((this.hover < 0) ? 3 : kg_U.clampI((this.hover - 1), 0, 6))); } else { if ((l_k == 'ArrowRight')) { (this.hover = ((this.hover < 0) ? 3 : kg_U.clampI((this.hover + 1), 0, 6))); } else { if ((((l_k == 'Enter') || (l_k == 'ArrowDown')) && (this.hover >= 0))) { { if ((hxGet(hxField(this.s, 'b'), this.hover) == 0)) { this.play(this.hover); } } } else { return false; } } }
return true; }
  void nw_kg_C4(dynamic l_a) { nw_kg_Duo(l_a, 'c4', (kg_C4R()..nw_kg_C4R()), <dynamic>['Loaves', 'Fishes']);
(this.ratio = 1.0);
(this.bg0 = (-7353880));
(this.bg1 = (-13668706)); }
}
class kg_CKR extends kg_Rules {
  static dynamic side(dynamic l_p) { if ((l_p == 0)) { return (-1); } else { if ((l_p < 3)) { return 0; } else { return 1; } } }
  static dynamic king(dynamic l_p) { if ((l_p != 2)) { return (l_p == 4); } else { return true; } }
  static dynamic DD = <dynamic>[<dynamic>[(-1), (-1)], <dynamic>[(-1), 1], <dynamic>[1, (-1)], <dynamic>[1, 1]];
  static dynamic goes(dynamic l_p, dynamic l_d) { if (!((l_p == 2) || (l_p == 4))) { { if ((((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1)) == 0)) { return (hxGet(l_d, 0) < 0); } else { return (hxGet(l_d, 0) > 0); } } } else { return true; } }
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 64)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_r = (l_i >> 3);
dynamic l_c = (l_i & 7);
HxArr.push(l_g, ((hxMod((l_r + l_c), 2) == 0) ? 0 : ((l_r < 3) ? 3 : ((l_r > 4) ? 1 : 0)))); } }
return <String, dynamic>{'b': l_g, 't': 0, 'q': 0}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic jumps(dynamic l_b, dynamic l_f, dynamic l_p, dynamic l_path, dynamic l_caps, dynamic l_out) { dynamic l_any = false;
dynamic l_r = (l_f >> 3);
dynamic l_c = (l_f & 7);
{ dynamic l_g = 0;
dynamic l_g__1 = kg_CKR.DD;
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (!(kg_CKR.goes(l_p, l_d) == true)) { continue; }
dynamic l_tr = (l_r + (2 * hxGet(l_d, 0)));
dynamic l_tc = (l_c + (2 * hxGet(l_d, 1)));
if (((((l_tr < 0) || (l_tr > 7)) || (l_tc < 0)) || (l_tc > 7))) { continue; }
dynamic l_mid = ((((l_r + hxGet(l_d, 0)) * 8) + l_c) + hxGet(l_d, 1));
dynamic l_to = ((l_tr * 8) + l_tc);
dynamic l_tmp;
if ((hxGet(l_b, l_to) == 0)) { { dynamic l_p__1 = hxGet(l_b, l_mid);
(l_tmp = (((l_p__1 == 0) ? (-1) : ((l_p__1 < 3) ? 0 : 1)) != (1 - ((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1))))); } } else { (l_tmp = true); }
if ((((l_tmp == true) || (hxGet(l_b, l_mid) == 0)) || (HxArr.indexOf(l_caps, l_mid, null) >= 0))) { continue; }
(l_any = true);
dynamic l_nb = HxArr.copy(l_b);
(hxSet(l_nb, l_f, 0));
(hxSet(l_nb, l_to, l_p));
dynamic l_cr = (!((l_p == 2) || (l_p == 4)) && (((((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1)) == 0) ? (l_tr == 0) : (l_tr == 7)) == true));
if ((l_cr == true)) { HxArr.push(l_out, <String, dynamic>{'p': HxArr.concat(l_path, <dynamic>[l_to]), 'x': HxArr.concat(l_caps, <dynamic>[l_mid])}); } else { this.jumps(l_nb, l_to, l_p, HxArr.concat(l_path, <dynamic>[l_to]), HxArr.concat(l_caps, <dynamic>[l_mid]), l_out); } } }
if ((!(l_any == true) && (l_caps.length > 0))) { HxArr.push(l_out, <String, dynamic>{'p': l_path, 'x': l_caps}); } }
  dynamic legal(dynamic l_s) { dynamic l_caps = <dynamic>[];
dynamic l_st = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 64)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = hxGet(hxField(l_s, 'b'), l_i);
if (((l_p == 0) || (((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1)) != hxField(l_s, 't')))) { continue; }
this.jumps(hxField(l_s, 'b'), l_i, l_p, <dynamic>[l_i], <dynamic>[], l_caps);
if ((l_caps.length == 0)) { { dynamic l_g__1 = 0;
dynamic l_g__2 = kg_CKR.DD;
while ((l_g__1 < l_g__2.length)) { dynamic l_d = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((kg_CKR.goes(l_p, l_d) == true)) { { dynamic l_r = ((l_i >> 3) + hxGet(l_d, 0));
dynamic l_c = ((l_i & 7) + hxGet(l_d, 1));
if ((((((l_r >= 0) && (l_r < 8)) && (l_c >= 0)) && (l_c < 8)) && (hxGet(hxField(l_s, 'b'), ((l_r * 8) + l_c)) == 0))) { HxArr.push(l_st, <String, dynamic>{'p': <dynamic>[l_i, ((l_r * 8) + l_c)], 'x': <dynamic>[]}); } } } } } } } }
if ((l_caps.length > 0)) { return l_caps; } else { return l_st; } }
  dynamic apply(dynamic l_s, dynamic l_m) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
dynamic l_f = hxGet(hxField(l_m, 'p'), 0);
dynamic l_to = hxGet(hxField(l_m, 'p'), (hxField(l_m, 'p').length - 1));
dynamic l_p = hxGet(l_b, l_f);
(hxSet(l_b, l_f, 0));
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_m, 'x');
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxSet(l_b, l_x, 0)); } }
dynamic l_r = (l_to >> 3);
dynamic l_o = l_p;
if (((l_p == 1) && (l_r == 0))) { (l_p = 2); }
if (((l_p == 3) && (l_r == 7))) { (l_p = 4); }
(hxSet(l_b, l_to, l_p));
return <String, dynamic>{'b': l_b, 't': (1 - hxField(l_s, 't')), 'q': (((hxField(l_m, 'x').length > 0) || (l_p != l_o)) ? 0 : (hxField(l_s, 'q') + 1))}; }
  dynamic tr;
  dynamic result(dynamic l_s) { if ((this.legal(l_s).length == 0)) { return <String, dynamic>{'w': (1 - hxField(l_s, 't')), 'text': null}; }
if ((hxField(l_s, 'q') >= 60)) { return <String, dynamic>{'w': (-1), 'text': this.tr('Thirty moves each without taking a piece.')}; }
return null; }
  dynamic score(dynamic l_s) { dynamic l_sc = 0;
{ dynamic l_g = 0;
while ((l_g < 64)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = hxGet(hxField(l_s, 'b'), l_i);
if ((l_p == 0)) { continue; }
dynamic l_v = (((l_p == 2) || (l_p == 4)) ? 170 : (100 + (((((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1)) == 0) ? (7 - (l_i >> 3)) : (l_i >> 3)) * 3)));
(l_sc = (l_sc + ((((l_p == 0) ? (-1) : ((l_p < 3) ? 0 : 1)) == hxField(l_s, 't')) ? l_v : (-l_v)))); } }
return l_sc; }
  dynamic depth(dynamic l_l) { if ((l_l == 'easy')) { return 2; } else { if ((l_l == 'medium')) { return 4; } else { return 8; } } }
  dynamic noise(dynamic l_l) { if ((l_l == 'easy')) { return 120; } else { if ((l_l == 'medium')) { return 20; } else { return 0; } } }
  void nw_kg_CKR() { nw_kg_Rules(); }
}
class kg_CK extends kg_Duo {
  dynamic path = <dynamic>[];
  dynamic gl;
  dynamic gt = 0.0;
  dynamic gp = 0;
  dynamic gone = <dynamic>[];
  dynamic drag = null;
  dynamic fresh() { (this.path = <dynamic>[]);
(this.drag = null); }
  dynamic moved(dynamic l_was, dynamic l_m) { (this.gl = l_m);
(this.gt = 0);
(this.gp = hxGet(hxField(l_was, 'b'), hxGet(hxField(l_m, 'p'), 0)));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(l_m, 'x');
while ((l_g__1 < l_g__2.length)) { dynamic l_x = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'i': l_x, 'p': hxGet(hxField(l_was, 'b'), l_x)}); } }
(this.gone = l_g); }
  dynamic busy() { return (this.gl != null); }
  dynamic step(dynamic l_dt) { if ((this.gl != null)) { { dynamic l_o = hxInt(this.gt);
(this.gt = (this.gt + (l_dt * 4.5)));
if (((hxInt(this.gt) != l_o) && (hxInt(this.gt) < (hxField(this.gl, 'p').length - 1)))) { this.a.sound('card', null); }
if ((this.gt >= (hxField(this.gl, 'p').length - 1))) { { (this.gl = null);
(this.gone = <dynamic>[]); } }
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic at(dynamic l_i) { dynamic l_v = ((this.flip() == true) ? (63 - l_i) : l_i);
dynamic l_q = (this.bw / 8);
return <dynamic>[(this.bx + (((l_v & 7) + 0.5) * l_q)), (this.by + (((l_v >> 3) + 0.5) * l_q))]; }
  dynamic man(dynamic l_v, dynamic l_x, dynamic l_y, dynamic l_r, [dynamic l_up]) { l_up ??= 0; dynamic l_d = (((l_v == 0) ? (-1) : ((l_v < 3) ? 0 : 1)) == 1);
this.a.oval((l_x + (l_r * 0.1)), ((l_y + (l_r * 0.22)) + (l_up * 0.5)), l_r, (l_r * 0.92), 1426063360);
(l_y = (l_y - l_up));
this.a.disc(l_x, (l_y + (l_r * 0.16)), l_r, ((l_d == true) ? (-14022100) : (-5799123)));
this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, (l_x - (l_r * 0.3)), (l_y - (l_r * 0.4)), (l_r * 1.7), 0, ((l_d == true) ? <dynamic>[(-6665573), (-11659441)] : <dynamic>[(-1303), (-1848950)]), <dynamic>[0, 1], false);
this.a.ring(l_x, l_y, (l_r * 0.72), ((l_d == true) ? (-1715106618) : (-1715891638)), (l_r * 0.07));
this.a.ring(l_x, l_y, (l_r * 0.5), ((l_d == true) ? 1724222662 : 1723437642), (l_r * 0.06));
if (((l_v == 2) || (l_v == 4))) { { dynamic l_s = (l_r * 0.5);
this.a.poly(<dynamic>[(l_x - l_s), (l_y + (l_s * 0.6)), (l_x - (l_s * 1.05)), (l_y - (l_s * 0.5)), (l_x - (l_s * 0.45)), (l_y + (l_s * 0.05)), l_x, (l_y - (l_s * 0.85)), (l_x + (l_s * 0.45)), (l_y + (l_s * 0.05)), (l_x + (l_s * 1.05)), (l_y - (l_s * 0.5)), (l_x + l_s), (l_y + (l_s * 0.6))], (-868018));
this.p.stroke((-8758766), (l_r * 0.06)); } } }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { this.man(((l_x == 0) ? 1 : 3), l_cx, l_cy, l_r, null); }
  dynamic cands() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.r.legal(this.s);
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_ok = (hxField(l_m, 'p').length >= this.path.length);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.path.length;
while ((l_g__3 < l_g__4)) { dynamic l_k = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if (((l_ok == true) && (hxGet(hxField(l_m, 'p'), l_k) != hxGet(this.path, l_k)))) { (l_ok = false); } } }
if ((l_ok == true)) { HxArr.push(l_g, l_m); } } }
return l_g; }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_q = (l_w / 8);
this.a.box((l_x - 9), (l_y - 7), (l_w + 18), (l_h + 20), 12, 1711276032);
this.a.shade((l_x - 9), (l_y - 9), (l_w + 18), (l_h + 18), 12, (-6526145), (-10601954));
{ dynamic l_g = 0;
while ((l_g < 64)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_d = (hxMod(((l_i >> 3) + (l_i & 7)), 2) == 1);
dynamic l_sx = (l_x + ((l_i & 7) * l_q));
dynamic l_sy = (l_y + ((l_i >> 3) * l_q));
this.a.box(l_sx, l_sy, (l_q + 0.5), (l_q + 0.5), 0, ((l_d == true) ? (-8762582) : (-992850))); } }
dynamic l_ok = this.can();
dynamic l_cs = ((l_ok == true) ? this.cands() : <dynamic>[]);
if ((l_ok == true)) { { if ((this.path.length == 0)) { { dynamic l_g__1 = 0;
while ((l_g__1 < l_cs.length)) { dynamic l_m = hxGet(l_cs, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_c = this.at(hxGet(hxField(l_m, 'p'), 0));
this.a.ring(hxGet(l_c, 0), hxGet(l_c, 1), (l_q * 0.46), (-856506034), (l_q * 0.06)); } } } else { { dynamic l_g__2 = 0;
while ((l_g__2 < l_cs.length)) { dynamic l_m__1 = hxGet(l_cs, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxField(l_m__1, 'p').length > this.path.length)) { { dynamic l_c__1 = this.at(hxGet(hxField(l_m__1, 'p'), this.path.length));
this.a.disc(hxGet(l_c__1, 0), hxGet(l_c__1, 1), (l_q * 0.17), (-856506034)); } } } } } } }
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.gone;
while ((l_g__3 < l_g__4.length)) { dynamic l_g__5 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_c__2 = this.at(hxField(l_g__5, 'i'));
this.p.save();
this.p.alpha((1 - (this.gt / kg_U.max(1, ((this.gl == null) ? 1 : (hxField(this.gl, 'p').length - 1))))));
this.man(hxField(l_g__5, 'p'), hxGet(l_c__2, 0), hxGet(l_c__2, 1), (l_q * 0.39), null);
this.p.restore(); } }
dynamic l_hide = ((this.gl != null) ? hxGet(hxField(this.gl, 'p'), (hxField(this.gl, 'p').length - 1)) : (-1));
{ dynamic l_g__6 = 0;
while ((l_g__6 < 64)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_v = hxGet(hxField(this.s, 'b'), l_i__1);
if ((((l_v == 0) || (l_i__1 == l_hide)) || ((this.path.length > 0) && (l_i__1 == hxGet(this.path, 0))))) { continue; }
dynamic l_c__3 = this.at(l_i__1);
this.man(l_v, hxGet(l_c__3, 0), hxGet(l_c__3, 1), (l_q * 0.39), null); } }
if ((this.gl != null)) { { dynamic l_k = kg_U.clampI(hxInt(this.gt), 0, (hxField(this.gl, 'p').length - 2));
dynamic l_f = kg_U.clamp((this.gt - l_k), 0, 1);
dynamic l_c__4 = this.at(hxGet(hxField(this.gl, 'p'), l_k));
dynamic l_d__1 = this.at(hxGet(hxField(this.gl, 'p'), (l_k + 1)));
dynamic l_e = ((l_f * l_f) * (3 - (2 * l_f)));
this.man(this.gp, (hxGet(l_c__4, 0) + ((hxGet(l_d__1, 0) - hxGet(l_c__4, 0)) * l_e)), (hxGet(l_c__4, 1) + ((hxGet(l_d__1, 1) - hxGet(l_c__4, 1)) * l_e)), (l_q * 0.39), ((HxMath.sin((l_f * 3.141592653589793)) * l_q) * 0.35)); } }
if ((this.path.length > 0)) { { dynamic l_c__5 = ((this.drag != null) ? this.drag : this.at(hxGet(this.path, (this.path.length - 1))));
this.man(hxGet(hxField(this.s, 'b'), hxGet(this.path, 0)), hxGet(l_c__5, 0), hxGet(l_c__5, 1), (l_q * 0.42), (l_q * 0.12)); } } }
  dynamic cell(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / (this.bw / 8)));
dynamic l_r = HxMath.floor(((l_y - this.by) / (this.bw / 8)));
if (((((l_c < 0) || (l_r < 0)) || (l_c > 7)) || (l_r > 7))) { return (-1); }
dynamic l_i = ((l_r * 8) + l_c);
if ((this.flip() == true)) { return (63 - l_i); } else { return l_i; } }
  dynamic to(dynamic l_i) { { dynamic l_g = 0;
dynamic l_g__1 = this.cands();
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((hxField(l_m, 'p').length > this.path.length) && (hxGet(hxField(l_m, 'p'), this.path.length) == l_i))) { { HxArr.push(this.path, l_i);
dynamic l_all = this.cands();
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_all.length)) { dynamic l_z = hxGet(l_all, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_z, 'p').length == this.path.length)) { HxArr.push(l_g__2, l_z); } } }
dynamic l_full = l_g__2;
if ((l_full.length == l_all.length)) { { (this.path = <dynamic>[]);
this.play(hxGet(l_full, 0)); } } else { this.a.sound('card', null); }
return true; } } } }
return false; }
  dynamic down(dynamic l_x, dynamic l_y) { if (!(this.can() == true)) { return null; }
dynamic l_i = this.cell(l_x, l_y);
if ((l_i < 0)) { { (this.path = <dynamic>[]);
return null; } }
if (((this.path.length > 0) && (this.to(l_i) == true))) { return null; }
(this.path = <dynamic>[]);
{ dynamic l_g = 0;
dynamic l_g__1 = this.r.legal(this.s);
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxGet(hxField(l_m, 'p'), 0) == l_i)) { { (this.path = <dynamic>[l_i]);
(this.drag = <dynamic>[l_x, l_y]);
this.a.sound('tap', 0.5);
break; } } } } }
  dynamic move(dynamic l_x, dynamic l_y) { if (((this.drag != null) && (this.path.length > 0))) { { (this.drag = <dynamic>[l_x, l_y]);
dynamic l_i = this.cell(l_x, l_y);
if ((((l_i >= 0) && (l_i != hxGet(this.path, (this.path.length - 1)))) && (this.path.length > 0))) { { dynamic l_c = this.at(l_i);
if ((kg_U.hyp((hxGet(l_c, 0) - l_x), (hxGet(l_c, 1) - l_y)) < ((this.bw / 8) * 0.3))) { { dynamic l_g = 0;
dynamic l_g__1 = this.cands();
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((hxField(l_m, 'p').length > (this.path.length + 1)) && (hxGet(hxField(l_m, 'p'), this.path.length) == l_i))) { { HxArr.push(this.path, l_i);
this.a.sound('card', null);
break; } } } } } } } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.drag == null)) { return null; }
(this.drag = null);
dynamic l_i = this.cell(l_x, l_y);
if ((((l_i >= 0) && (this.path.length > 0)) && (l_i != hxGet(this.path, (this.path.length - 1))))) { this.to(l_i); } }
  void nw_kg_CK(dynamic l_a) { dynamic l_r = (kg_CKR()..nw_kg_CKR());
nw_kg_Duo(l_a, 'checkers', l_r, <dynamic>['Light pieces', 'Dark pieces']);
(l_r.tr = (dynamic l_s) { return l_a.T(l_s, null); });
(this.flips = true);
(this.bg0 = (-9614283));
(this.bg1 = (-13426406));
(this.tap = 'card'); }
}
class kg_MCR extends kg_Rules {
  dynamic init(dynamic l_n) { return <String, dynamic>{'p': <dynamic>[4, 4, 4, 4, 4, 4, 0, 4, 4, 4, 4, 4, 4, 0], 't': 0, 'last': (-1)}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic legal(dynamic l_s) { dynamic l_g = <dynamic>[];
{ if ((hxGet(hxField(l_s, 'p'), (hxField(l_s, 't') * 7)) > 0)) { HxArr.push(l_g, (hxField(l_s, 't') * 7)); }
if ((hxGet(hxField(l_s, 'p'), ((hxField(l_s, 't') * 7) + 1)) > 0)) { HxArr.push(l_g, ((hxField(l_s, 't') * 7) + 1)); }
if ((hxGet(hxField(l_s, 'p'), ((hxField(l_s, 't') * 7) + 2)) > 0)) { HxArr.push(l_g, ((hxField(l_s, 't') * 7) + 2)); }
if ((hxGet(hxField(l_s, 'p'), ((hxField(l_s, 't') * 7) + 3)) > 0)) { HxArr.push(l_g, ((hxField(l_s, 't') * 7) + 3)); }
if ((hxGet(hxField(l_s, 'p'), ((hxField(l_s, 't') * 7) + 4)) > 0)) { HxArr.push(l_g, ((hxField(l_s, 't') * 7) + 4)); }
if ((hxGet(hxField(l_s, 'p'), ((hxField(l_s, 't') * 7) + 5)) > 0)) { HxArr.push(l_g, ((hxField(l_s, 't') * 7) + 5)); } }
return l_g; }
  dynamic apply(dynamic l_s, dynamic l_k) { dynamic l_p = HxArr.copy(hxField(l_s, 'p'));
dynamic l_n = hxGet(l_p, l_k);
dynamic l_i = l_k;
dynamic l_mine = ((hxField(l_s, 't') == 1) ? 13 : 6);
dynamic l_his = (19 - l_mine);
(hxSet(l_p, l_k, 0));
while ((l_n > 0)) { (l_i = hxMod((l_i + 1), 14));
if ((l_i == l_his)) { continue; }
hxPost(hxGet(l_p, l_i), hxSet(l_p, l_i, hxGet(l_p, l_i) + 1));
(l_n = l_n - 1); }
dynamic l_t = (1 - hxField(l_s, 't'));
if ((l_i == l_mine)) { (l_t = hxField(l_s, 't')); } else { if ((((hxGet(l_p, l_i) == 1) && (((hxField(l_s, 't') == 1) ? ((l_i >= 7) && (l_i <= 12)) : (l_i <= 5)) == true)) && (hxGet(l_p, (12 - l_i)) > 0))) { { (hxSet(l_p, l_mine, (hxGet(l_p, l_mine) + (hxGet(l_p, (12 - l_i)) + 1))));
(hxSet(l_p, (12 - l_i), 0));
(hxSet(l_p, l_i, 0)); } } }
dynamic l_a = 0;
dynamic l_b = 0;
{ { (l_a = (l_a + hxGet(l_p, 0)));
(l_b = (l_b + hxGet(l_p, 7))); }
{ (l_a = (l_a + hxGet(l_p, 1)));
(l_b = (l_b + hxGet(l_p, 8))); }
{ (l_a = (l_a + hxGet(l_p, 2)));
(l_b = (l_b + hxGet(l_p, 9))); }
{ (l_a = (l_a + hxGet(l_p, 3)));
(l_b = (l_b + hxGet(l_p, 10))); }
{ (l_a = (l_a + hxGet(l_p, 4)));
(l_b = (l_b + hxGet(l_p, 11))); }
{ (l_a = (l_a + hxGet(l_p, 5)));
(l_b = (l_b + hxGet(l_p, 12))); } }
if (((l_a == 0) || (l_b == 0))) { { (hxSet(l_p, 6, (hxGet(l_p, 6) + l_a)));
(hxSet(l_p, 13, (hxGet(l_p, 13) + l_b)));
{ { (hxSet(l_p, 0, 0));
(hxSet(l_p, 7, 0)); }
{ (hxSet(l_p, 1, 0));
(hxSet(l_p, 8, 0)); }
{ (hxSet(l_p, 2, 0));
(hxSet(l_p, 9, 0)); }
{ (hxSet(l_p, 3, 0));
(hxSet(l_p, 10, 0)); }
{ (hxSet(l_p, 4, 0));
(hxSet(l_p, 11, 0)); }
{ (hxSet(l_p, 5, 0));
(hxSet(l_p, 12, 0)); } } } }
return <String, dynamic>{'p': l_p, 't': l_t, 'last': l_i}; }
  dynamic result(dynamic l_s) { { if ((hxGet(hxField(l_s, 'p'), 0) > 0)) { return null; }
if ((hxGet(hxField(l_s, 'p'), 1) > 0)) { return null; }
if ((hxGet(hxField(l_s, 'p'), 2) > 0)) { return null; }
if ((hxGet(hxField(l_s, 'p'), 3) > 0)) { return null; }
if ((hxGet(hxField(l_s, 'p'), 4) > 0)) { return null; }
if ((hxGet(hxField(l_s, 'p'), 5) > 0)) { return null; } }
return <String, dynamic>{'w': ((hxGet(hxField(l_s, 'p'), 6) == hxGet(hxField(l_s, 'p'), 13)) ? (-1) : ((hxGet(hxField(l_s, 'p'), 6) > hxGet(hxField(l_s, 'p'), 13)) ? 0 : 1)), 'text': hxAdd(hxAdd(hxGet(hxField(l_s, 'p'), 6), ' – '), hxGet(hxField(l_s, 'p'), 13))}; }
  dynamic score(dynamic l_s) { dynamic l_d = (hxGet(hxField(l_s, 'p'), 6) - hxGet(hxField(l_s, 'p'), 13));
if ((hxField(l_s, 't') == 1)) { return (-l_d); } else { return l_d; } }
  dynamic depth(dynamic l_l) { if ((l_l == 'easy')) { return 2; } else { if ((l_l == 'medium')) { return 5; } else { return 10; } } }
  dynamic noise(dynamic l_l) { if ((l_l == 'easy')) { return 6; } else { if ((l_l == 'medium')) { return 1; } else { return 0; } } }
  void nw_kg_MCR() { nw_kg_Rules(); }
}
class kg_MC extends kg_Duo {
  dynamic show = null;
  dynamic left = 0;
  dynamic at = 0;
  dynamic wait = 0.0;
  dynamic who = 0;
  dynamic hop = 0.0;
  dynamic upright = false;
  dynamic size(dynamic l_w, dynamic l_h) { (this.upright = (l_h > l_w));
(this.ratio = ((this.upright == true) ? 0.56 : 2.6)); }
  dynamic fresh() { (this.show = null); }
  dynamic moved(dynamic l_was, dynamic l_k) { (this.show = HxArr.copy(hxField(l_was, 'p')));
(this.left = hxGet(this.show, l_k));
(hxSet(this.show, l_k, 0));
(this.at = l_k);
(this.who = hxField(l_was, 't'));
(this.wait = 0.22); }
  dynamic busy() { return (this.show != null); }
  dynamic step(dynamic l_dt) { if ((this.show != null)) { { (this.wait = (this.wait - l_dt));
if ((this.wait <= 0)) { { if ((this.left > 0)) { { do { (this.at = hxMod((this.at + 1), 14)); } while ((this.at == ((this.who == 1) ? 6 : 13)));
hxPost(hxGet(this.show, this.at), hxSet(this.show, this.at, hxGet(this.show, this.at) + 1));
hxPost(this.left, this.left = this.left - 1);
this.a.sound('step', 0.8);
(this.wait = ((this.left > 0) ? 0.2 : 0.45)); } } else { { if ((HxStd.string(this.show) != HxStd.string(hxField(this.s, 'p')))) { this.a.sound('good', null); }
(this.show = null); } } } }
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { this.seed(l_cx, l_cy, l_r, l_x); }
  dynamic seed(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_c) { this.a.disc((l_x + (l_r * 0.1)), (l_y + (l_r * 0.2)), l_r, 1426063360);
this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, (l_x - (l_r * 0.35)), (l_y - (l_r * 0.4)), (l_r * 1.6), 0, ((l_c == 0) ? <dynamic>[(-4178), (-2909662)] : ((l_c == 1) ? <dynamic>[(-3563282), (-10605170)] : ((l_c == 2) ? <dynamic>[(-599616), (-6533333)] : <dynamic>[(-2232110), (-10780868)]))), <dynamic>[0, 1], false); }
  dynamic pit(dynamic l_k) { dynamic l_me = ((this.flip() == true) ? 1 : 0);
dynamic l_mine = ((l_k < 7) ? 0 : 1);
dynamic l_j = hxMod(l_k, 7);
dynamic l_low = (l_mine == l_me);
if ((this.upright == true)) { { dynamic l_q = (this.bh / 8);
if ((l_j == 6)) { return <dynamic>[(this.bx + (this.bw / 2)), ((l_low == true) ? ((this.by + this.bh) - (l_q * 0.55)) : (this.by + (l_q * 0.55))), (this.bw * 0.42), (l_q * 0.42)]; }
return <dynamic>[((l_low == true) ? (this.bx + (this.bw * 0.74)) : (this.bx + (this.bw * 0.26))), ((l_low == true) ? (this.by + (l_q * (1.5 + l_j))) : ((this.by + this.bh) - (l_q * (1.5 + l_j)))), kg_U.min((this.bw * 0.2), (l_q * 0.45)), kg_U.min((this.bw * 0.2), (l_q * 0.45))]; } }
dynamic l_q__1 = (this.bw / 8);
if ((l_j == 6)) { return <dynamic>[((l_low == true) ? ((this.bx + this.bw) - (l_q__1 * 0.55)) : (this.bx + (l_q__1 * 0.55))), (this.by + (this.bh / 2)), (l_q__1 * 0.4), (this.bh * 0.4)]; }
return <dynamic>[((l_low == true) ? (this.bx + (l_q__1 * (1.5 + l_j))) : ((this.bx + this.bw) - (l_q__1 * (1.5 + l_j)))), ((l_low == true) ? (this.by + (this.bh * 0.74)) : (this.by + (this.bh * 0.26))), kg_U.min((l_q__1 * 0.45), (this.bh * 0.2)), kg_U.min((l_q__1 * 0.45), (this.bh * 0.2))]; }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { this.a.box((l_x - 4), (l_y + 6), (l_w + 8), (l_h + 6), 40, 1426063360);
this.a.shade((l_x - 4), (l_y - 4), (l_w + 8), (l_h + 8), 40, (-4622273), (-8632800));
this.p.save();
this.p.begin();
this.p.round((l_x - 4), (l_y - 4), (l_w + 8), (l_h + 8), 40);
this.p.clip(false);
{ dynamic l_g = 0;
while ((l_g < 14)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_yy = (l_y + ((l_h * l_i) / 14));
this.p.begin();
this.p.to((l_x - 4), l_yy);
this.p.quad((l_x + (l_w * 0.5)), (l_yy + ((hxMod(l_i, 3) - 1) * 9)), ((l_x + l_w) + 4), (l_yy + 5));
this.p.stroke(574626822, (2 + hxMod(l_i, 3))); } }
this.p.restore();
dynamic l_v = ((this.show != null) ? this.show : hxField(this.s, 'p'));
dynamic l_ok = this.can();
dynamic l_lg = ((l_ok == true) ? this.r.legal(this.s) : <dynamic>[]);
dynamic l_r2 = kg_U.rng(3);
{ dynamic l_g__1 = 0;
while ((l_g__1 < 14)) { dynamic l_k = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_q = this.pit(l_k);
dynamic l_st = (hxMod(l_k, 7) == 6);
dynamic l_mine = ((l_k < 7) ? 0 : 1);
this.p.begin();
this.p.round((hxGet(l_q, 0) - hxGet(l_q, 2)), (hxGet(l_q, 1) - hxGet(l_q, 3)), (hxGet(l_q, 2) * 2), (hxGet(l_q, 3) * 2), kg_U.min(hxGet(l_q, 2), hxGet(l_q, 3)));
this.p.grad(false, hxGet(l_q, 0), (hxGet(l_q, 1) - hxGet(l_q, 3)), hxGet(l_q, 0), (hxGet(l_q, 1) + hxGet(l_q, 3)), <dynamic>[(-11917809), (-7711703)], <dynamic>[0, 1], false);
this.p.stroke((((l_ok == true) && (HxArr.indexOf(l_lg, l_k, null) >= 0)) ? (-868018) : (((l_k == hxField(this.s, 'last')) && (this.show == null)) ? (-855638017) : ((l_mine == 0) ? 1727185230 : 1721396176))), (((l_ok == true) && (HxArr.indexOf(l_lg, l_k, null) >= 0)) ? 3.5 : 2));
dynamic l_n = hxGet(l_v, l_k);
dynamic l_u = kg_U.min(hxGet(l_q, 2), hxGet(l_q, 3));
dynamic l_sr = kg_U.min((l_u * ((l_st == true) ? 0.24 : 0.25)), 11);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = ((l_n > 24) ? 24 : l_n);
while ((l_g__2 < l_g__3)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_an = ((l_i__1 * 2.4) + l_k);
dynamic l_d = ((HxMath.sqrt((l_i__1 + 0.3)) * l_sr) * ((l_st == true) ? 1.25 : 1.05));
dynamic l_sx = (HxMath.cos(l_an) * l_d);
dynamic l_sy = (HxMath.sin(l_an) * l_d);
if ((l_st == true)) { { if ((this.upright == true)) { { (l_sx = (l_sx * 2.1));
(l_sy = (l_sy * 0.72)); } } else { { (l_sy = (l_sy * 2.1));
(l_sx = (l_sx * 0.72)); } } } }
this.seed((hxGet(l_q, 0) + kg_U.clamp(l_sx, ((-hxGet(l_q, 2)) + (l_sr * 1.4)), (hxGet(l_q, 2) - (l_sr * 1.4)))), (hxGet(l_q, 1) + kg_U.clamp(l_sy, ((-hxGet(l_q, 3)) + (l_sr * 1.4)), (hxGet(l_q, 3) - (l_sr * 1.4)))), l_sr, hxMod(((l_i__1 * 7) + l_k), 4)); } }
dynamic l_tx; if (((this.upright == true) && !(l_st == true))) { { 
l_tx = ((hxGet(l_q, 0) > (l_x + (l_w / 2))) ? ((hxGet(l_q, 0) - hxGet(l_q, 2)) - 15) : ((hxGet(l_q, 0) + hxGet(l_q, 2)) + 15)); } } else { l_tx = (((l_st == true) && (this.upright == true)) ? (hxGet(l_q, 0) + ((hxGet(l_q, 0) > 0) ? (hxGet(l_q, 2) - 20) : 0)) : hxGet(l_q, 0)); }
dynamic l_ty = ((this.upright == true) ? hxGet(l_q, 1) : ((l_st == true) ? ((hxGet(l_q, 1) - hxGet(l_q, 3)) + 18) : ((hxGet(l_q, 1) > (l_y + (l_h / 2))) ? ((hxGet(l_q, 1) - hxGet(l_q, 3)) - 12) : ((hxGet(l_q, 1) + hxGet(l_q, 3)) + 12))));
this.a.halo(hxAdd('', l_n), l_tx, l_ty, ((l_st == true) ? 24 : 18), (-1), (-1440083450), 4, null); } }
if (((this.show != null) && (this.left > 0))) { { dynamic l_q__1 = this.pit(this.at);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = ((this.left > 8) ? 8 : this.left);
while ((l_g__4 < l_g__5)) { dynamic l_i__2 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
this.seed((hxGet(l_q__1, 0) + ((hxMod(l_i__2, 3) - 1) * 9)), ((hxGet(l_q__1, 1) - 26) - (hxInt((l_i__2 / 3)) * 8)), 8, hxMod(l_i__2, 4)); } } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if (!(this.can() == true)) { return null; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.r.legal(this.s);
while ((l_g < l_g__1.length)) { dynamic l_k = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_q = this.pit(l_k);
if (((HxMath.abs((l_x - hxGet(l_q, 0))) < (hxGet(l_q, 2) + 8)) && (HxMath.abs((l_y - hxGet(l_q, 1))) < (hxGet(l_q, 3) + 8)))) { { this.play(l_k);
return null; } } } } }
  void nw_kg_MC(dynamic l_a) { nw_kg_Duo(l_a, 'mancala', (kg_MCR()..nw_kg_MCR()), <dynamic>['Gold', 'Purple']);
(this.flips = true);
(this.bg0 = (-2508406));
(this.bg1 = (-7511240));
(this.delay = 0.7); }
}
class kg_NMR extends kg_Rules {
  static dynamic ADJ = <dynamic>[<dynamic>[1, 9], <dynamic>[0, 2, 4], <dynamic>[1, 14], <dynamic>[4, 10], <dynamic>[1, 3, 5, 7], <dynamic>[4, 13], <dynamic>[7, 11], <dynamic>[4, 6, 8], <dynamic>[7, 12], <dynamic>[0, 10, 21], <dynamic>[3, 9, 11, 18], <dynamic>[6, 10, 15], <dynamic>[8, 13, 17], <dynamic>[5, 12, 14, 20], <dynamic>[2, 13, 23], <dynamic>[11, 16], <dynamic>[15, 17, 19], <dynamic>[12, 16], <dynamic>[10, 19], <dynamic>[16, 18, 20, 22], <dynamic>[13, 19], <dynamic>[9, 22], <dynamic>[19, 21, 23], <dynamic>[14, 22]];
  static dynamic MILLS = <dynamic>[<dynamic>[0, 1, 2], <dynamic>[3, 4, 5], <dynamic>[6, 7, 8], <dynamic>[9, 10, 11], <dynamic>[12, 13, 14], <dynamic>[15, 16, 17], <dynamic>[18, 19, 20], <dynamic>[21, 22, 23], <dynamic>[0, 9, 21], <dynamic>[3, 10, 18], <dynamic>[6, 11, 15], <dynamic>[1, 4, 7], <dynamic>[16, 19, 22], <dynamic>[8, 12, 17], <dynamic>[5, 13, 20], <dynamic>[2, 14, 23]];
  static dynamic XY = <dynamic>[<dynamic>[0, 0], <dynamic>[3, 0], <dynamic>[6, 0], <dynamic>[1, 1], <dynamic>[3, 1], <dynamic>[5, 1], <dynamic>[2, 2], <dynamic>[3, 2], <dynamic>[4, 2], <dynamic>[0, 3], <dynamic>[1, 3], <dynamic>[2, 3], <dynamic>[4, 3], <dynamic>[5, 3], <dynamic>[6, 3], <dynamic>[2, 4], <dynamic>[3, 4], <dynamic>[4, 4], <dynamic>[1, 5], <dynamic>[3, 5], <dynamic>[5, 5], <dynamic>[0, 6], <dynamic>[3, 6], <dynamic>[6, 6]];
  static dynamic OF = (() { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 24)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = kg_NMR.MILLS;
while ((l_g__3 < l_g__4.length)) { dynamic l_m = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((HxArr.indexOf(l_m, l_i, null) >= 0)) { HxArr.push(l_g__2, l_m); } } }
HxArr.push(l_g, l_g__2); } }
return l_g; } })();
  static dynamic mill(dynamic l_b, dynamic l_i) { dynamic l_v = hxGet(l_b, l_i);
if ((l_v != 0)) { { dynamic l_g = 0;
dynamic l_g__1 = hxGet(kg_NMR.OF, l_i);
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((((hxGet(l_b, hxGet(l_m, 0)) == l_v) && (hxGet(l_b, hxGet(l_m, 1)) == l_v)) && (hxGet(l_b, hxGet(l_m, 2)) == l_v))) { return true; } } } }
return false; }
  static dynamic count(dynamic l_b, dynamic l_v) { dynamic l_n = 0;
{ dynamic l_g = 0;
while ((l_g < l_b.length)) { dynamic l_x = hxGet(l_b, l_g);
(l_g = l_g + 1);
if ((l_x == l_v)) { (l_n = l_n + 1); } } }
return l_n; }
  dynamic tr;
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0); }
return <String, dynamic>{'b': l_g, 'h': <dynamic>[9, 9], 't': 0, 'q': 0, 'last': (-1)}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic legal(dynamic l_s) { dynamic l_me = (hxField(l_s, 't') + 1);
dynamic l_b = <dynamic>[hxField(l_s, 'b')];
dynamic l_o = <dynamic>[];
dynamic l_free = <dynamic>[<dynamic>[]];
dynamic l_his = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(hxGet(l_b, 0), l_i) == (3 - l_me))) { { HxArr.push(l_his, l_i);
if (!(kg_NMR.mill(hxGet(l_b, 0), l_i) == true)) { HxArr.push(hxGet(l_free, 0), l_i); } } } } }
if ((hxGet(l_free, 0).length == 0)) { (hxSet(l_free, 0, l_his)); }
dynamic l_add; l_add = (dynamic l_f, dynamic l_t) { if ((l_f >= 0)) { (hxSet(hxGet(l_b, 0), l_f, 0)); }
(hxSet(hxGet(l_b, 0), l_t, l_me));
dynamic l_m = kg_NMR.mill(hxGet(l_b, 0), l_t);
(hxSet(hxGet(l_b, 0), l_t, 0));
if ((l_f >= 0)) { (hxSet(hxGet(l_b, 0), l_f, l_me)); }
if (((l_m == true) && (hxGet(l_free, 0).length > 0))) { { dynamic l_g__1 = 0;
while ((l_g__1 < hxGet(l_free, 0).length)) { dynamic l_x = hxGet(hxGet(l_free, 0), l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_o, <String, dynamic>{'f': l_f, 't': l_t, 'r': l_x}); } } } else { HxArr.push(l_o, <String, dynamic>{'f': l_f, 't': l_t, 'r': (-1)}); } };
(hxSet(l_b, 0, HxArr.copy(hxGet(l_b, 0))));
if ((hxGet(hxField(l_s, 'h'), hxField(l_s, 't')) > 0)) { { dynamic l_g__2 = 0;
while ((l_g__2 < 24)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((hxGet(hxGet(l_b, 0), l_i__1) == 0)) { l_add((-1), l_i__1); } } } } else { { dynamic l_fly = (kg_NMR.count(hxGet(l_b, 0), l_me) == 3);
{ dynamic l_g__3 = 0;
while ((l_g__3 < 24)) { dynamic l_i__2 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if ((hxGet(hxGet(l_b, 0), l_i__2) == l_me)) { { dynamic l_to;
if ((l_fly == true)) { { dynamic l_g__4 = <dynamic>[];
{ HxArr.push(l_g__4, 0);
HxArr.push(l_g__4, 1);
HxArr.push(l_g__4, 2);
HxArr.push(l_g__4, 3);
HxArr.push(l_g__4, 4);
HxArr.push(l_g__4, 5);
HxArr.push(l_g__4, 6);
HxArr.push(l_g__4, 7);
HxArr.push(l_g__4, 8);
HxArr.push(l_g__4, 9);
HxArr.push(l_g__4, 10);
HxArr.push(l_g__4, 11);
HxArr.push(l_g__4, 12);
HxArr.push(l_g__4, 13);
HxArr.push(l_g__4, 14);
HxArr.push(l_g__4, 15);
HxArr.push(l_g__4, 16);
HxArr.push(l_g__4, 17);
HxArr.push(l_g__4, 18);
HxArr.push(l_g__4, 19);
HxArr.push(l_g__4, 20);
HxArr.push(l_g__4, 21);
HxArr.push(l_g__4, 22);
HxArr.push(l_g__4, 23); }
(l_to = l_g__4); } } else { (l_to = hxGet(kg_NMR.ADJ, l_i__2)); }
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_to.length)) { dynamic l_j = hxGet(l_to, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((hxGet(hxGet(l_b, 0), l_j) == 0)) { l_add(l_i__2, l_j); } } } } } } } } }
return l_o; }
  dynamic apply(dynamic l_s, dynamic l_m) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
dynamic l_h = HxArr.copy(hxField(l_s, 'h'));
if ((hxField(l_m, 'f') >= 0)) { (hxSet(l_b, hxField(l_m, 'f'), 0)); } else { hxPost(hxGet(l_h, hxField(l_s, 't')), hxSet(l_h, hxField(l_s, 't'), hxGet(l_h, hxField(l_s, 't')) - 1)); }
(hxSet(l_b, hxField(l_m, 't'), (hxField(l_s, 't') + 1)));
if ((hxField(l_m, 'r') >= 0)) { (hxSet(l_b, hxField(l_m, 'r'), 0)); }
return <String, dynamic>{'b': l_b, 'h': l_h, 't': (1 - hxField(l_s, 't')), 'q': ((hxField(l_m, 'r') >= 0) ? 0 : (hxField(l_s, 'q') + 1)), 'last': hxField(l_m, 't')}; }
  dynamic result(dynamic l_s) { { if (((hxGet(hxField(l_s, 'h'), 0) == 0) && (kg_NMR.count(hxField(l_s, 'b'), 1) < 3))) { return <String, dynamic>{'w': 1, 'text': null}; }
if (((hxGet(hxField(l_s, 'h'), 1) == 0) && (kg_NMR.count(hxField(l_s, 'b'), 2) < 3))) { return <String, dynamic>{'w': 0, 'text': null}; } }
if ((this.legal(l_s).length == 0)) { return <String, dynamic>{'w': (1 - hxField(l_s, 't')), 'text': null}; }
if ((hxField(l_s, 'q') >= 80)) { return <String, dynamic>{'w': (-1), 'text': this.tr('Forty moves each without a mill.')}; }
return null; }
  dynamic score(dynamic l_s) { dynamic l_me = (hxField(l_s, 't') + 1);
dynamic l_b = hxField(l_s, 'b');
dynamic l_sc = ((((kg_NMR.count(l_b, l_me) + hxGet(hxField(l_s, 'h'), hxField(l_s, 't'))) - kg_NMR.count(l_b, (3 - l_me))) - hxGet(hxField(l_s, 'h'), (1 - hxField(l_s, 't')))) * 30);
{ dynamic l_g = 0;
dynamic l_g__1 = kg_NMR.MILLS;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_x = 0;
dynamic l_o = 0;
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_m.length)) { dynamic l_i = hxGet(l_m, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxGet(l_b, l_i) == l_me)) { (l_x = l_x + 1); } else { if ((hxGet(l_b, l_i) != 0)) { (l_o = l_o + 1); } } } }
if (((l_o == 0) && (l_x == 2))) { (l_sc = (l_sc + 6)); }
if (((l_x == 0) && (l_o == 2))) { (l_sc = (l_sc - 6)); }
if ((l_x == 3)) { (l_sc = (l_sc + 4)); }
if ((l_o == 3)) { (l_sc = (l_sc - 4)); } } }
return l_sc; }
  dynamic order(dynamic l_s, dynamic l_m) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_m.length)) { dynamic l_k = hxGet(l_m, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_k, 'r') >= 0)) { HxArr.push(l_g, l_k); } } }
dynamic l_x = l_g;
if ((l_x.length == 0)) { return l_m; } else { { dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_m.length)) { dynamic l_k__1 = hxGet(l_m, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_k__1, 'r') < 0)) { HxArr.push(l_g__2, l_k__1); } } }
return HxArr.concat(l_x, l_g__2); } } }
  dynamic depth(dynamic l_l) { if ((l_l == 'easy')) { return 1; } else { if ((l_l == 'medium')) { return 2; } else { return 5; } } }
  dynamic noise(dynamic l_l) { if ((l_l == 'easy')) { return 40; } else { if ((l_l == 'medium')) { return 6; } else { return 0; } } }
  void nw_kg_NMR() { nw_kg_Rules(); }
}
class kg_NM extends kg_Duo {
  dynamic from = (-1);
  dynamic pend;
  dynamic gm;
  dynamic gt = 0.0;
  dynamic gs = 0;
  dynamic fresh() { (this.from = (-1));
(this.pend = null); }
  dynamic moved(dynamic l_was, dynamic l_m) { (this.gm = l_m);
(this.gt = 0);
(this.gs = hxField(l_was, 't')); }
  dynamic busy() { return (this.gm != null); }
  dynamic step(dynamic l_dt) { if ((this.gm != null)) { { (this.gt = (this.gt + (l_dt * 3.2)));
if ((this.gt >= ((hxField(this.gm, 'r') >= 0) ? 1.8 : 1))) { { if ((hxField(this.gm, 'r') >= 0)) { this.a.sound('match', null); }
(this.gm = null); } }
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { this.a.oval((l_cx + (l_r * 0.12)), (l_cy + (l_r * 0.25)), l_r, (l_r * 0.95), 1426063360);
this.p.begin();
this.p.arc(l_cx, l_cy, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, (l_cx - (l_r * 0.35)), (l_cy - (l_r * 0.45)), (l_r * 1.7), 0, ((l_x == 0) ? <dynamic>[(-1), (-3555410)] : <dynamic>[(-9804686), (-15462118)]), <dynamic>[0, 1], false);
this.a.ring(l_cx, l_cy, (l_r * 0.62), ((l_x == 0) ? 1720745830 : 1722393269), (l_r * 0.08)); }
  dynamic at(dynamic l_i) { dynamic l_m = (this.bw * 0.09);
dynamic l_q = ((this.bw - (l_m * 2)) / 6);
return <dynamic>[((this.bx + l_m) + (hxGet(hxGet(kg_NMR.XY, l_i), 0) * l_q)), ((this.by + l_m) + (hxGet(hxGet(kg_NMR.XY, l_i), 1) * l_q))]; }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.box(l_x, (l_y + 6), l_w, l_h, 18, 1426063360);
this.a.shade(l_x, l_y, l_w, l_h, 18, (-1518940), (-3562138));
this.a.edge((l_x + 5), (l_y + 5), (l_w - 10), (l_h - 10), 14, 1435130402, 2);
dynamic l_ink = (-9747424);
dynamic l_lw = (l_w * 0.011);
dynamic l_ln; l_ln = (dynamic l_i, dynamic l_j) { dynamic l_c = l_gthis.at(l_i);
dynamic l_d = l_gthis.at(l_j);
l_gthis.a.seg(hxGet(l_c, 0), hxGet(l_c, 1), hxGet(l_d, 0), hxGet(l_d, 1), l_ink, l_lw); };
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_i__1 = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxGet(kg_NMR.ADJ, l_i__1);
while ((l_g__1 < l_g__2.length)) { dynamic l_j__1 = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((l_j__1 > l_i__1)) { l_ln(l_i__1, l_j__1); } } } } }
dynamic l_R = (l_w * 0.052);
dynamic l_b = HxArr.copy(hxField(this.s, 'b'));
dynamic l_ok = this.can();
dynamic l_L = ((l_ok == true) ? this.r.legal(this.s) : <dynamic>[]);
if ((this.pend != null)) { { if ((hxField(this.pend, 'f') >= 0)) { (hxSet(l_b, hxField(this.pend, 'f'), 0)); }
(hxSet(l_b, hxField(this.pend, 't'), (hxField(this.s, 't') + 1))); } }
dynamic l_hide = ((this.gm != null) ? hxField(this.gm, 't') : (-1));
{ dynamic l_g__3 = 0;
while ((l_g__3 < 24)) { dynamic l_i__2 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_c__1 = this.at(l_i__2);
dynamic l_mark = 0;
this.a.disc(hxGet(l_c__1, 0), hxGet(l_c__1, 1), (l_w * 0.016), l_ink);
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_L.length)) { dynamic l_m = hxGet(l_L, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((this.pend != null)) { { if ((((hxField(l_m, 'f') == hxField(this.pend, 'f')) && (hxField(l_m, 't') == hxField(this.pend, 't'))) && (hxField(l_m, 'r') == l_i__2))) { (l_mark = 2); } } } else { if ((((this.from >= 0) ? ((hxField(l_m, 'f') == this.from) && (hxField(l_m, 't') == l_i__2)) : ((hxGet(hxField(this.s, 'h'), hxField(this.s, 't')) > 0) ? false : (hxField(l_m, 'f') == l_i__2))) == true)) { (l_mark = 1); } } } }
if (((hxGet(l_b, l_i__2) != 0) && (l_i__2 != l_hide))) { { dynamic l_z = (((this.gm != null) && (hxField(this.gm, 'r') == l_i__2)) ? 0 : 1);
this.piece((hxGet(l_b, l_i__2) - 1), hxGet(l_c__1, 0), hxGet(l_c__1, 1), ((l_i__2 == this.from) ? (l_R * 1.15) : l_R)); } }
if ((l_mark == 1)) { this.a.ring(hxGet(l_c__1, 0), hxGet(l_c__1, 1), ((hxGet(l_b, l_i__2) != 0) ? (l_R * 1.18) : (l_R * 0.55)), (-868018), (l_w * 0.01)); }
if ((l_mark == 2)) { this.a.ring(hxGet(l_c__1, 0), hxGet(l_c__1, 1), (l_R * 1.25), (-4179669), (l_w * 0.014)); }
if ((((l_i__2 == hxField(this.s, 'last')) && (this.gm == null)) && (l_mark == 0))) { this.a.ring(hxGet(l_c__1, 0), hxGet(l_c__1, 1), (l_R * 1.1), (-1711276033), 2); } } }
if ((this.gm != null)) { { dynamic l_d__1 = this.at(hxField(this.gm, 't'));
dynamic l_c__2 = ((hxField(this.gm, 'f') >= 0) ? this.at(hxField(this.gm, 'f')) : <dynamic>[((this.gs == 0) ? (l_x + (l_w * 0.2)) : (l_x + (l_w * 0.8))), (l_y - 40.0)]);
dynamic l_f = kg_U.min(1, this.gt);
dynamic l_e = ((l_f * l_f) * (3 - (2 * l_f)));
if ((hxField(this.gm, 'r') >= 0)) { { dynamic l_k = this.at(hxField(this.gm, 'r'));
dynamic l_o = kg_U.clamp(((this.gt - 1) / 0.8), 0, 1);
this.p.save();
this.p.alpha((1 - l_o));
this.piece((1 - this.gs), hxGet(l_k, 0), (hxGet(l_k, 1) - (l_o * 30)), l_R);
this.p.restore(); } }
this.piece(this.gs, (hxGet(l_c__2, 0) + ((hxGet(l_d__1, 0) - hxGet(l_c__2, 0)) * l_e)), ((hxGet(l_c__2, 1) + ((hxGet(l_d__1, 1) - hxGet(l_c__2, 1)) * l_e)) - (HxMath.sin((l_f * 3.141592653589793)) * 14)), l_R); } }
{ if ((hxGet(hxField(this.s, 'h'), 0) > 0)) { { dynamic l_g__5 = 0;
dynamic l_g__6 = hxGet(hxField(this.s, 'h'), 0);
while ((l_g__5 < l_g__6)) { dynamic l_i__3 = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_c__3 = this.at(10);
this.piece(0, (((l_w * 0.5) + l_x) + ((-1) * ((l_w * 0.035) + ((l_i__3 * l_w) * 0.0125)))), ((l_y + (l_h * 0.5)) + ((-l_w) * 0.03)), (l_w * 0.026)); } } }
if ((hxGet(hxField(this.s, 'h'), 1) > 0)) { { dynamic l_g__7 = 0;
dynamic l_g__8 = hxGet(hxField(this.s, 'h'), 1);
while ((l_g__7 < l_g__8)) { dynamic l_i__4 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_c__4 = this.at(13);
this.piece(1, (((l_w * 0.5) + l_x) + ((l_w * 0.035) + ((l_i__4 * l_w) * 0.0125))), ((l_y + (l_h * 0.5)) + (l_w * 0.03)), (l_w * 0.026)); } } } } }
  dynamic down(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if (!(this.can() == true)) { return null; }
dynamic l_i = <dynamic>[(-1)];
dynamic l_bd = (this.bw * 0.085);
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_c = this.at(l_k);
dynamic l_d = kg_U.hyp((hxGet(l_c, 0) - l_x), (hxGet(l_c, 1) - l_y));
if ((l_d < l_bd)) { { (l_bd = l_d);
(hxSet(l_i, 0, l_k)); } } } }
if ((hxGet(l_i, 0) < 0)) { return null; }
dynamic l_L = this.r.legal(this.s);
dynamic l_aim; l_aim = (dynamic l_f) { dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_L.length)) { dynamic l_m = hxGet(l_L, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((hxField(l_m, 'f') == l_f) && (hxField(l_m, 't') == hxGet(l_i, 0)))) { HxArr.push(l_g__1, l_m); } } }
dynamic l_ms = l_g__1;
if ((l_ms.length == 0)) { return false; }
if ((hxField(hxGet(l_ms, 0), 'r') < 0)) { l_gthis.play(hxGet(l_ms, 0)); } else { { (l_gthis.pend = <String, dynamic>{'f': l_f, 't': hxGet(l_i, 0), 'r': (-1)});
(l_gthis.msg = l_gthis.a.T('A mill! Tap a piece of the other player to take it.', null));
l_gthis.a.sound('good', null); } }
return true; };
if ((this.pend != null)) { { { dynamic l_g__3 = 0;
while ((l_g__3 < l_L.length)) { dynamic l_m__1 = hxGet(l_L, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((((hxField(l_m__1, 'f') == hxField(this.pend, 'f')) && (hxField(l_m__1, 't') == hxField(this.pend, 't'))) && (hxField(l_m__1, 'r') == hxGet(l_i, 0)))) { { (this.pend = null);
this.play(l_m__1);
return null; } } } }
return null; } }
if ((hxGet(hxField(this.s, 'h'), hxField(this.s, 't')) > 0)) { { l_aim((-1));
return null; } }
if (((this.from >= 0) && (l_aim(this.from) == true))) { return null; }
(this.from = (-1));
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_L.length)) { dynamic l_m__2 = hxGet(l_L, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((hxField(l_m__2, 'f') == hxGet(l_i, 0))) { { (this.from = hxGet(l_i, 0));
this.a.sound('tap', 0.5);
break; } } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if (((this.from >= 0) && (this.pend == null))) { { dynamic l_c = this.at(this.from);
if ((kg_U.hyp((hxGet(l_c, 0) - l_x), (hxGet(l_c, 1) - l_y)) > (this.bw * 0.1))) { this.down(l_x, l_y); } } } }
  void nw_kg_NM(dynamic l_a) { dynamic l_r = (kg_NMR()..nw_kg_NMR());
nw_kg_Duo(l_a, 'morris', l_r, <dynamic>['White', 'Black']);
(l_r.tr = (dynamic l_s) { return l_a.T(l_s, null); });
(this.bg0 = (-9532581));
(this.bg1 = (-13679056));
(this.tap = 'card');
(this.delay = 0.6); }
}
class kg_TTR extends kg_Rules {
  static dynamic L = <dynamic>[<dynamic>[0, 1, 2], <dynamic>[3, 4, 5], <dynamic>[6, 7, 8], <dynamic>[0, 3, 6], <dynamic>[1, 4, 7], <dynamic>[2, 5, 8], <dynamic>[0, 4, 8], <dynamic>[2, 4, 6]];
  static dynamic line(dynamic l_b) { { dynamic l_g = 0;
dynamic l_g__1 = kg_TTR.L;
while ((l_g < l_g__1.length)) { dynamic l_l = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((((hxGet(l_b, hxGet(l_l, 0)) != 0) && (hxGet(l_b, hxGet(l_l, 0)) == hxGet(l_b, hxGet(l_l, 1)))) && (hxGet(l_b, hxGet(l_l, 1)) == hxGet(l_b, hxGet(l_l, 2))))) { return l_l; } } }
return null; }
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0); }
return <String, dynamic>{'b': l_g, 't': hxMod((l_n + 1), 2)}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic legal(dynamic l_s) { dynamic l_g = <dynamic>[];
{ if ((hxGet(hxField(l_s, 'b'), 0) == 0)) { HxArr.push(l_g, 0); }
if ((hxGet(hxField(l_s, 'b'), 1) == 0)) { HxArr.push(l_g, 1); }
if ((hxGet(hxField(l_s, 'b'), 2) == 0)) { HxArr.push(l_g, 2); }
if ((hxGet(hxField(l_s, 'b'), 3) == 0)) { HxArr.push(l_g, 3); }
if ((hxGet(hxField(l_s, 'b'), 4) == 0)) { HxArr.push(l_g, 4); }
if ((hxGet(hxField(l_s, 'b'), 5) == 0)) { HxArr.push(l_g, 5); }
if ((hxGet(hxField(l_s, 'b'), 6) == 0)) { HxArr.push(l_g, 6); }
if ((hxGet(hxField(l_s, 'b'), 7) == 0)) { HxArr.push(l_g, 7); }
if ((hxGet(hxField(l_s, 'b'), 8) == 0)) { HxArr.push(l_g, 8); } }
return l_g; }
  dynamic apply(dynamic l_s, dynamic l_m) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
(hxSet(l_b, l_m, (hxField(l_s, 't') + 1)));
return <String, dynamic>{'b': l_b, 't': (1 - hxField(l_s, 't'))}; }
  dynamic result(dynamic l_s) { dynamic l_l = kg_TTR.line(hxField(l_s, 'b'));
if ((l_l != null)) { return <String, dynamic>{'w': (hxGet(hxField(l_s, 'b'), hxGet(l_l, 0)) - 1), 'text': null}; }
if ((HxArr.indexOf(hxField(l_s, 'b'), 0, null) < 0)) { return <String, dynamic>{'w': (-1), 'text': null}; } else { return null; } }
  dynamic depth(dynamic l_l) { if ((l_l == 'hard')) { return 9; } else { if ((l_l == 'medium')) { return 2; } else { return 1; } } }
  dynamic ai(dynamic l_s, dynamic l_l) { if ((((l_l == 'easy') && (kg_U.rnd() < 0.7)) || ((l_l == 'medium') && (kg_U.rnd() < 0.2)))) { return kg_U.pick(this.legal(l_s)); } else { return super.ai(l_s, l_l); } }
  void nw_kg_TTR() { nw_kg_Rules(); }
}
class kg_TT extends kg_Duo {
  dynamic pop = 1.0;
  dynamic last = (-1);
  dynamic wrap() { dynamic l_w = this.r.result(this.s);
return <String, dynamic>{'b': hxField(this.s, 'b'), 'turn': (hxField(this.s, 't') + 1), 'starter': ((hxMod(this.n, 2) == 1) ? 2 : 1), 'over': (l_w != null), 'score': <String, dynamic>{'me': hxGet(this.tally, 0), 'draw': hxGet(this.tally, 2), 'them': hxGet(this.tally, 1)}, 'n': this.n}; }
  dynamic take(dynamic l_w) { if (((l_w == null) || (hxField(l_w, 'b') == null))) { return null; }
dynamic l_b = hxField(l_w, 'b');
dynamic l_t = hxField(l_w, 'turn');
(this.s = <String, dynamic>{'b': l_b, 't': (l_t - 1)});
if ((hxField(l_w, 'n') != null)) { (this.n = hxField(l_w, 'n')); } else { { dynamic l_m = 0;
{ dynamic l_g = 0;
while ((l_g < l_b.length)) { dynamic l_x = hxGet(l_b, l_g);
(l_g = l_g + 1);
if ((l_x != 0)) { (l_m = l_m + 1); } } }
if (((l_m == 0) && (this.over == true))) { { (this.over = false);
(this.a.card = null); } } } }
if ((hxField(l_w, 'score') != null)) { (this.tally = <dynamic>[hxField(hxField(l_w, 'score'), 'me'), hxField(hxField(l_w, 'score'), 'them'), hxField(hxField(l_w, 'score'), 'draw')]); } }
  dynamic news(dynamic l_d, dynamic l_same) { if ((((l_d != null) && (hxField(l_d, 'state') != null)) && (hxField(hxField(l_d, 'state'), 'n') == null))) { (hxPut(hxField(l_d, 'state'), 'n', this.n)); }
super.news(l_d, l_same); }
  dynamic rematch() { super.rematch();
if ((this.mode == 'net')) { (this.ss = <dynamic>[0, 1]); } }
  dynamic moved(dynamic l_was, dynamic l_m) { (this.pop = 0);
(this.last = l_m); }
  dynamic step(dynamic l_dt) { if ((this.pop < 1)) { { (this.pop = kg_U.min(1, (this.pop + (l_dt * 4))));
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { if ((l_x == 0)) { { this.p.begin();
this.p.to((l_cx - l_r), l_cy);
this.p.quad((l_cx - (l_r * 0.1)), (l_cy - (l_r * 0.95)), (l_cx + (l_r * 0.55)), l_cy);
this.p.quad((l_cx - (l_r * 0.1)), (l_cy + (l_r * 0.95)), (l_cx - l_r), l_cy);
this.p.close();
this.p.grad(false, l_cx, (l_cy - (l_r * 0.5)), l_cx, (l_cy + (l_r * 0.5)), <dynamic>[(-19641), (-2070997)], <dynamic>[0, 1], false);
this.p.stroke((-7456238), (l_r * 0.07));
this.a.poly(<dynamic>[(l_cx + (l_r * 0.42)), l_cy, (l_cx + l_r), (l_cy - (l_r * 0.5)), (l_cx + (l_r * 0.82)), l_cy, (l_cx + l_r), (l_cy + (l_r * 0.5))], (-2070997));
this.p.stroke((-7456238), (l_r * 0.07));
this.a.disc((l_cx - (l_r * 0.55)), (l_cy - (l_r * 0.1)), (l_r * 0.11), (-12970490));
this.p.begin();
this.p.arc((l_cx - (l_r * 0.35)), l_cy, (l_r * 0.36), (l_r * 0.36), (-1), 1);
this.p.stroke((-1718732270), (l_r * 0.07)); } } else { { this.p.begin();
this.p.to((l_cx - (l_r * 0.95)), (l_cy + (l_r * 0.5)));
this.p.quad((l_cx - (l_r * 0.1)), (l_cy + (l_r * 0.95)), (l_cx + (l_r * 0.45)), (l_cy + (l_r * 0.2)));
this.p.quad((l_cx + (l_r * 0.6)), (l_cy - (l_r * 0.1)), (l_cx + (l_r * 0.62)), (l_cy - (l_r * 0.2)));
this.p.quad((l_cx + (l_r * 0.66)), (l_cy - (l_r * 0.62)), (l_cx + (l_r * 0.32)), (l_cy - (l_r * 0.55)));
this.p.quad((l_cx + (l_r * 0.1)), (l_cy - (l_r * 0.5)), l_cx, (l_cy - (l_r * 0.1)));
this.p.quad((l_cx - (l_r * 0.3)), (l_cy + (l_r * 0.2)), (l_cx - (l_r * 0.95)), (l_cy + (l_r * 0.5)));
this.p.close();
this.p.fill((-1), false);
this.p.stroke((-10719354), (l_r * 0.07));
this.p.begin();
this.p.to((l_cx + (l_r * 0.05)), (l_cy + (l_r * 0.1)));
this.p.quad((l_cx - (l_r * 0.2)), (l_cy - (l_r * 0.9)), (l_cx - (l_r * 0.85)), (l_cy - (l_r * 0.85)));
this.p.quad((l_cx - (l_r * 0.9)), (l_cy - (l_r * 0.1)), (l_cx - (l_r * 0.25)), (l_cy + (l_r * 0.4)));
this.p.close();
this.p.fill((-985347), false);
this.p.stroke((-10719354), (l_r * 0.07));
this.a.poly(<dynamic>[(l_cx + (l_r * 0.6)), (l_cy - (l_r * 0.42)), (l_cx + (l_r * 0.9)), (l_cy - (l_r * 0.3)), (l_cx + (l_r * 0.6)), (l_cy - (l_r * 0.22))], (-1531846));
this.a.disc((l_cx + (l_r * 0.42)), (l_cy - (l_r * 0.36)), (l_r * 0.07), (-14536641));
this.p.begin();
this.p.to((l_cx + (l_r * 0.88)), (l_cy - (l_r * 0.3)));
this.p.quad((l_cx + (l_r * 1.05)), (l_cy - (l_r * 0.05)), (l_cx + (l_r * 0.95)), (l_cy + (l_r * 0.15)));
this.p.stroke((-11765190), (l_r * 0.08));
this.a.oval((l_cx + l_r), l_cy, (l_r * 0.13), (l_r * 0.07), (-10577336)); } } }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_q = (l_w / 3);
dynamic l_l = kg_TTR.line(hxField(this.s, 'b'));
{ dynamic l_g = 0;
while ((l_g < 9)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_cx = (l_x + ((hxMod(l_i, 3) + 0.5) * l_q));
dynamic l_cy = (l_y + ((hxInt((l_i / 3)) + 0.5) * l_q));
dynamic l_g__1 = ((l_l != null) && (HxArr.indexOf(l_l, l_i, null) >= 0));
this.a.box((l_cx - (l_q * 0.46)), (l_cy - (l_q * 0.44)), (l_q * 0.92), (l_q * 0.92), 18, 856697408);
this.a.shade((l_cx - (l_q * 0.46)), (l_cy - (l_q * 0.46)), (l_q * 0.92), (l_q * 0.92), 18, ((l_g__1 == true) ? (-3920) : (-525313)), ((l_g__1 == true) ? (-868018) : (-2758668)));
if ((hxGet(hxField(this.s, 'b'), l_i) != 0)) { { dynamic l_z = ((l_i == this.last) ? ((1 - HxMath.pow((1 - this.pop), 3)) + (HxMath.sin((this.pop * 3.141592653589793)) * 0.15)) : 1);
this.piece((hxGet(hxField(this.s, 'b'), l_i) - 1), l_cx, l_cy, ((l_q * 0.3) * kg_U.max(0.05, l_z))); } } } } }
  dynamic up(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / (this.bw / 3)));
dynamic l_r = HxMath.floor(((l_y - this.by) / (this.bw / 3)));
if ((((((l_c >= 0) && (l_r >= 0)) && (l_c < 3)) && (l_r < 3)) && (hxGet(hxField(this.s, 'b'), ((l_r * 3) + l_c)) == 0))) { this.play(((l_r * 3) + l_c)); } }
  void nw_kg_TT(dynamic l_a) { nw_kg_Duo(l_a, 'ttt', (kg_TTR()..nw_kg_TTR()), <dynamic>['Fish', 'Dove']);
(this.bg0 = (-6368026));
(this.bg1 = (-10776651)); }
}
class kg_Puzzle extends kg_Game {
  dynamic ch;
  dynamic race;
  dynamic clockT = 0.0;
  dynamic extra = 0.0;
  dynamic ended = false;
  dynamic make() { return null; }
  dynamic start() { if ((this.ch == null)) { (this.ch = this.make()); }
this.ready(); }
  dynamic ready() {  }
  dynamic step(dynamic l_dt) { dynamic l_o = hxInt(this.clockT);
if ((!(this.ended == true) && !(this.over == true))) { (this.clockT = (this.clockT + l_dt)); }
return (hxInt(this.clockT) != l_o); }
  dynamic secs() { return (this.clockT + this.extra); }
  dynamic head(dynamic l_s, dynamic l_w, [dynamic l_c]) { l_c ??= (-1); dynamic l_l = ((this.a.rtl == true) ? (l_w - 14) : 14.0);
dynamic l_q = ((this.a.rtl == true) ? 1 : (-1));
dynamic l_r = ((this.a.rtl == true) ? 64.0 : (l_w - 64));
dynamic l_t = hxAdd('⏱ ', kg_U.clock(this.secs()));
dynamic l_tw = this.p.width(l_t, 16, true);
this.a.txt(l_t, l_r, (this.a.top + 28), 16, l_c, true, (-l_q), null);
this.a.txt(l_s, l_l, (this.a.top + 28), 16, l_c, true, l_q, ((l_w - 90) - l_tw));
return (this.a.top + 54); }
  dynamic finish(dynamic l_r, dynamic l_text, [dynamic l_best]) { l_best ??= ''; if ((this.ended == true)) { return null; }
(this.ended = true);
if ((this.race != null)) { { this.a.sound('success', null);
dynamic l_f = this.race;
this.a.after(0.8, () { l_f(l_r); }); } } else { this.a.won(hxAdd(l_text, ((l_best == '') ? '' : hxAdd('\n', l_best))), null, null); } }
  dynamic bestLine(dynamic l_score, dynamic l_low, dynamic l_show) { dynamic l_b = this.a.best(this.id, this.a.level, l_score, l_low);
return hxAdd(((hxField(l_b, 'fresh') == true) ? hxAdd('🌟 ', this.a.T('A new personal best!', null)) : ''), ((hxField(l_b, 'best') != l_score) ? hxAdd(hxAdd(this.a.T('Your best', null), ': '), l_show(hxField(l_b, 'best'))) : '')); }
  dynamic veil(dynamic l_w, dynamic l_h, [dynamic l_c0, dynamic l_c1]) { l_c0 ??= (-12964765); l_c1 ??= (-15265752); this.a.shade(0, 0, l_w, l_h, 0, l_c0, l_c1); }
  void nw_kg_Puzzle(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Game(l_a);
(this.ch = l_ch);
(this.race = l_race); }
}
class kg_Tiles extends kg_Puzzle {
  static dynamic PIC = <dynamic>['☦', '🐟', '🕊️', '🐑', '🍞', '🍇', '🪔', '🕯️', '🌈', '⭐', '👑', '🌿', '🌾', '🦁', '🦅', '🐂', '👼', '📜', '📖', '🗝️', '🐚', '⛪', '🔔', '🌴', '🌼', '🏺', '💧', '🔥', '☀️', '🌙', '⛰️', '🌳', '🐋', '🐪', '🍯', '⚓', '🧺', '🐦'];
  static dynamic LAY = (() { { dynamic l_g = HxStringMap();
l_g.set('easy', <dynamic>[<dynamic>[6, 4], <dynamic>[5, 3], <dynamic>[4, 2], <dynamic>[1, 1]]);
l_g.set('medium', <dynamic>[<dynamic>[8, 5], <dynamic>[7, 4], <dynamic>[6, 3], <dynamic>[3, 2]]);
l_g.set('hard', <dynamic>[<dynamic>[10, 6], <dynamic>[9, 5], <dynamic>[8, 4], <dynamic>[5, 3], <dynamic>[2, 2]]);
return l_g; } })();
  dynamic P = <dynamic>[];
  dynamic ab = <dynamic>[];
  dynamic lf = <dynamic>[];
  dynamic rt = <dynamic>[];
  dynamic on = <dynamic>[];
  dynamic kind = <dynamic>[];
  dynamic sel = (-1);
  dynamic hist = <dynamic>[];
  dynamic W = 0;
  dynamic H = 0;
  dynamic NL = 0;
  dynamic fly = <dynamic>[];
  dynamic no = (-1);
  dynamic noT = 0.0;
  dynamic glow = <dynamic>[];
  dynamic glowT = 0.0;
  dynamic used = false;
  dynamic u = 20.0;
  dynamic v = 25.0;
  dynamic d = 5.0;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic turned = false;
  dynamic make() { return 1; }
  dynamic ready() { (this.turned = (this.a.h > (this.a.w * 1.1)));
dynamic l_L = kg_Tiles.LAY.get(((kg_Tiles.LAY.exists(this.a.level) == true) ? this.a.level : 'easy'));
if ((this.turned == true)) { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_L.length)) { dynamic l_x = hxGet(l_L, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <dynamic>[hxGet(l_x, 1), hxGet(l_x, 0)]); } }
(l_L = l_g); } }
(this.W = (hxGet(hxGet(l_L, 0), 0) * 2));
(this.H = (hxGet(hxGet(l_L, 0), 1) * 2));
(this.NL = l_L.length);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_L.length;
while ((l_g__2 < l_g__3)) { dynamic l_z = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_q = hxGet(l_L, l_z);
dynamic l_ox = ((this.W - (hxGet(l_q, 0) * 2)) / 2);
dynamic l_oy = ((this.H - (hxGet(l_q, 1) * 2)) / 2);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxGet(l_q, 1);
while ((l_g__4 < l_g__5)) { dynamic l_j = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
{ dynamic l_g__6 = 0;
dynamic l_g__7 = hxGet(l_q, 0);
while ((l_g__6 < l_g__7)) { dynamic l_i = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
HxArr.push(this.P, <String, dynamic>{'x': (l_ox + (l_i * 2)), 'y': (l_oy + (l_j * 2)), 'z': l_z}); } } } } } }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = this.P.length;
while ((l_g__8 < l_g__9)) { dynamic l_i__1 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
HxArr.push(this.ab, <dynamic>[]);
HxArr.push(this.lf, <dynamic>[]);
HxArr.push(this.rt, <dynamic>[]);
{ dynamic l_g__10 = 0;
dynamic l_g__11 = this.P.length;
while ((l_g__10 < l_g__11)) { dynamic l_j__1 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
dynamic l_dx = (hxField(hxGet(this.P, l_j__1), 'x') - hxField(hxGet(this.P, l_i__1), 'x'));
dynamic l_dy = (hxField(hxGet(this.P, l_j__1), 'y') - hxField(hxGet(this.P, l_i__1), 'y'));
if ((((hxField(hxGet(this.P, l_j__1), 'z') == (hxField(hxGet(this.P, l_i__1), 'z') + 1)) && (HxMath.abs(l_dx) < 2)) && (HxMath.abs(l_dy) < 2))) { HxArr.push(hxGet(this.ab, l_i__1), l_j__1); }
if ((((l_i__1 != l_j__1) && (hxField(hxGet(this.P, l_j__1), 'z') == hxField(hxGet(this.P, l_i__1), 'z'))) && (HxMath.abs(l_dy) < 2))) { { if ((l_dx == (-2))) { HxArr.push(hxGet(this.lf, l_i__1), l_j__1); }
if ((l_dx == 2)) { HxArr.push(hxGet(this.rt, l_i__1), l_j__1); } } } } }
HxArr.push(this.on, true);
HxArr.push(this.kind, 0); } }
dynamic l_n = hxInt((this.P.length / 2));
dynamic l_g__12 = <dynamic>[];
{ dynamic l_g__13 = 0;
dynamic l_g__14 = kg_Tiles.PIC.length;
while ((l_g__13 < l_g__14)) { dynamic l_k = hxPost(l_g__13, l_g__13 = l_g__13 + 1);
HxArr.push(l_g__12, l_k); } }
dynamic l_pl = kg_U.shuffle(l_g__12);
dynamic l_nk = kg_U.clampI(HxMath.ceil((l_n / 2)), 1, l_pl.length);
dynamic l_g__15 = <dynamic>[];
{ dynamic l_g__16 = 0;
dynamic l_g__17 = l_n;
while ((l_g__16 < l_g__17)) { dynamic l_i__2 = hxPost(l_g__16, l_g__16 = l_g__16 + 1);
HxArr.push(l_g__15, hxGet(l_pl, hxMod(l_i__2, l_nk))); } }
dynamic l_ks = l_g__15;
dynamic l_g__18 = <dynamic>[];
{ dynamic l_g__19 = 0;
dynamic l_g__20 = this.P.length;
while ((l_g__19 < l_g__20)) { dynamic l_i__3 = hxPost(l_g__19, l_g__19 = l_g__19 + 1);
HxArr.push(l_g__18, l_i__3); } }
dynamic l_o = this.deal(l_g__18, l_ks);
if ((l_o != null)) { { dynamic l_g__21 = 0;
dynamic l_g__22 = this.P.length;
while ((l_g__21 < l_g__22)) { dynamic l_i__4 = hxPost(l_g__21, l_g__21 = l_g__21 + 1);
(hxSet(this.kind, l_i__4, l_o.get(l_i__4))); } } } }
  dynamic free(dynamic l_i, dynamic l_h) { { dynamic l_g = 0;
dynamic l_g__1 = hxGet(this.ab, l_i);
while ((l_g < l_g__1.length)) { dynamic l_k = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxGet(l_h, l_k) == true)) { return false; } } }
dynamic l_l = false;
dynamic l_r = false;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxGet(this.lf, l_i);
while ((l_g__2 < l_g__3.length)) { dynamic l_k__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxGet(l_h, l_k__1) == true)) { (l_l = true); } } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxGet(this.rt, l_i);
while ((l_g__4 < l_g__5.length)) { dynamic l_k__2 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((hxGet(l_h, l_k__2) == true)) { (l_r = true); } } }
return !((l_l == true) && (l_r == true)); }
  dynamic deal(dynamic l_ix, dynamic l_ks) { { dynamic l_g = 0;
while ((l_g < 300)) { dynamic l_t = hxPost(l_g, l_g = l_g + 1);
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.P.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, false); } }
dynamic l_h = l_g__1;
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_ix.length)) { dynamic l_i__1 = hxGet(l_ix, l_g__4);
(l_g__4 = l_g__4 + 1);
(hxSet(l_h, l_i__1, true)); } }
dynamic l_left = l_ix.length;
dynamic l_o = <dynamic>[];
while ((l_left > 0)) { dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_ix.length)) { dynamic l_i__2 = hxGet(l_ix, l_g__6);
(l_g__6 = l_g__6 + 1);
if (((hxGet(l_h, l_i__2) == true) && (this.free(l_i__2, l_h) == true))) { HxArr.push(l_g__5, l_i__2); } } }
dynamic l_f = kg_U.shuffle(l_g__5);
if ((l_f.length < 2)) { break; }
(hxSet(l_h, hxGet(l_f, 0), false));
(hxSet(l_h, hxGet(l_f, 1), false));
HxArr.push(l_o, hxGet(l_f, 0));
HxArr.push(l_o, hxGet(l_f, 1));
(l_left = (l_left - 2)); }
if ((l_left == 0)) { { dynamic l_m = HxIntMap();
dynamic l_s = kg_U.shuffle(l_ks);
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_s.length;
while ((l_g__7 < l_g__8)) { dynamic l_k = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
{ dynamic l_v = hxGet(l_s, l_k);
l_m.set(hxGet(l_o, (2 * l_k)), l_v); }
{ dynamic l_v__1 = hxGet(l_s, l_k);
l_m.set(hxGet(l_o, ((2 * l_k) + 1)), l_v__1); } } }
return l_m; } } } }
return null; }
  dynamic pairs() { dynamic l_by = HxIntMap();
{ dynamic l_g = 0;
dynamic l_g__1 = this.P.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if (((hxGet(this.on, l_i) == true) && (this.free(l_i, this.on) == true))) { { if ((l_by.exists(hxGet(this.kind, l_i)) == true)) { return <dynamic>[l_by.get(hxGet(this.kind, l_i)), l_i]; }
l_by.set(hxGet(this.kind, l_i), l_i); } } } }
return null; }
  dynamic left() { dynamic l_n = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = this.on;
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_x == true)) { (l_n = l_n + 1); } } }
return l_n; }
  dynamic help() { return this.a.T('Find two tiles that are the same and tap them both. A tile can be taken only when nothing is on top of it and its left or right side is open.', null); }
  dynamic step(dynamic l_dt) { dynamic l_m = (((this.fly.length > 0) || (this.noT > 0)) || (this.glowT > 0));
{ dynamic l_g = 0;
dynamic l_g__1 = this.fly;
while ((l_g < l_g__1.length)) { dynamic l_f = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxPut(l_f, 't', (hxField(l_f, 't') + (l_dt * 1.8)))); } }
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.fly;
while ((l_g__3 < l_g__4.length)) { dynamic l_f__1 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_f__1, 't') < 1)) { HxArr.push(l_g__2, l_f__1); } } }
(this.fly = l_g__2);
(this.noT = (this.noT - l_dt));
(this.glowT = (this.glowT - l_dt));
if (!(super.step(l_dt) == true)) { return l_m; } else { return true; } }
  dynamic at(dynamic l_i) { return <dynamic>[(((this.bx + (hxField(hxGet(this.P, l_i), 'x') * this.u)) - (hxField(hxGet(this.P, l_i), 'z') * this.d)) + (this.NL * this.d)), (((this.by + (hxField(hxGet(this.P, l_i), 'y') * this.v)) - (hxField(hxGet(this.P, l_i), 'z') * this.d)) + (this.NL * this.d))]; }
  dynamic one(dynamic l_i, dynamic l_x, dynamic l_y, dynamic l_k, dynamic l_blk, dynamic l_s) { dynamic l_w = ((this.u * 2) - 1);
dynamic l_h = ((this.v * 2) - 1);
dynamic l_r = (this.u * 0.26);
dynamic l_e = this.d;
this.p.begin();
this.p.round((l_x + l_e), (l_y + l_e), l_w, l_h, l_r);
this.p.fill((-8760028), false);
this.p.begin();
this.p.round((l_x + (l_e * 0.5)), (l_y + (l_e * 0.5)), l_w, l_h, l_r);
this.p.fill((-2506874), false);
this.a.shade(l_x, l_y, l_w, l_h, l_r, ((l_s == true) ? (-4192) : (-524)), ((l_s == true) ? (-536742) : (-858941)));
if ((hxGet(kg_Tiles.PIC, l_k) == '☦')) { this.cross((l_x + (l_w / 2)), (l_y + (l_h / 2)), (l_h * 0.34)); } else { this.a.txt(hxGet(kg_Tiles.PIC, l_k), (l_x + (l_w / 2)), (l_y + (l_h / 2)), (this.u * 1.25), (-14016707), null, null, null); }
if ((l_blk == true)) { this.a.box(l_x, l_y, l_w, l_h, l_r, 1430268432); }
this.a.edge(l_x, l_y, l_w, l_h, l_r, ((l_s == true) ? (-4684277) : 1720740394), ((l_s == true) ? 2.4 : 1)); }
  dynamic cross(dynamic l_x, dynamic l_y, dynamic l_r) { dynamic l_g = (-7722466);
dynamic l_t = (l_r * 0.2);
this.a.box((l_x - (l_t / 2)), (l_y - l_r), l_t, (l_r * 2), 1, l_g);
this.a.box((l_x - (l_r * 0.34)), (l_y - (l_r * 0.74)), (l_r * 0.68), l_t, 1, l_g);
this.a.box((l_x - (l_r * 0.64)), (l_y - (l_r * 0.38)), (l_r * 1.28), l_t, 1, l_g);
this.a.poly(<dynamic>[(l_x - (l_r * 0.42)), (l_y + (l_r * 0.26)), (l_x + (l_r * 0.42)), (l_y + (l_r * 0.54)), (l_x + (l_r * 0.42)), ((l_y + (l_r * 0.54)) + l_t), (l_x - (l_r * 0.42)), ((l_y + (l_r * 0.26)) + l_t)], l_g); }
  dynamic draw(dynamic l_w, dynamic l_h) { this.veil(l_w, l_h, (-13665700), (-15781852));
dynamic l_tp = this.head(hxAdd('🀄 ', this.left()), l_w, null);
dynamic l_ah = (((l_h - l_tp) - this.a.bottom) - 62);
(this.u = kg_U.min(((l_w - 16) / (this.W + 1.4)), (l_ah / ((this.H * 1.24) + 1.4))));
(this.v = (this.u * 1.24));
(this.d = (this.u * 0.2));
(this.bx = ((((l_w - (this.W * this.u)) - (this.NL * this.d)) / 2) - this.d));
(this.by = (l_tp + (((l_ah - (this.H * this.v)) - (this.NL * this.d)) / 2)));
{ dynamic l_g = 0;
dynamic l_g__1 = this.NL;
while ((l_g < l_g__1)) { dynamic l_z = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.P.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((hxGet(this.on, l_i) == true) && (hxField(hxGet(this.P, l_i), 'z') == l_z))) { { dynamic l_c = this.at(l_i);
dynamic l_f = this.free(l_i, this.on);
dynamic l_sh = (((l_i == this.no) && (this.noT > 0)) ? (HxMath.sin((this.noT * 50)) * 3) : 0);
this.one(l_i, (hxGet(l_c, 0) + l_sh), hxGet(l_c, 1), hxGet(this.kind, l_i), (!(l_f == true) && (this.a.level != 'hard')), ((l_i == this.sel) || (((this.glowT > 0) && (HxArr.indexOf(this.glow, l_i, null) >= 0)) && (hxMod(hxInt((this.glowT * 4)), 2) == 0)))); } } } } } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.fly;
while ((l_g__4 < l_g__5.length)) { dynamic l_f__1 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_k = hxField(l_f__1, 't');
this.p.save();
this.p.alpha((1 - l_k));
this.p.move((hxField(l_f__1, 'x') + this.u), (hxField(l_f__1, 'y') + this.v));
this.p.scale((1 + (l_k * 0.5)), (1 + (l_k * 0.5)));
this.a.txt(hxGet(kg_Tiles.PIC, hxField(l_f__1, 'k')), 0, ((-l_k) * 50), (this.u * 1.6), (-1), null, null, null);
this.p.restore(); } }
dynamic l_z__1 = kg_U.min(((l_w - 28) / 3), 180);
dynamic l_x = (((l_w - (l_z__1 * 3)) - 12) / 2);
dynamic l_y = ((l_h - this.a.bottom) - 54);
this.a.btn(hxAdd('💡 ', this.a.T('Hint', null)), l_x, l_y, l_z__1, 44, this.hint, false, null);
this.a.btn(hxAdd('↶ ', this.a.T('Undo', null)), ((l_x + l_z__1) + 6), l_y, l_z__1, 44, this.undo, false, null);
this.a.btn(hxAdd('🔀 ', this.a.T('Shuffle', null)), ((l_x + (2 * l_z__1)) + 12), l_y, l_z__1, 44, this.mix, (!(this.ended == true) && (this.pairs() == null)), null); }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
dynamic l_i = (-1);
dynamic l_bz = (-1);
{ dynamic l_g = 0;
dynamic l_g__1 = this.P.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(this.on, l_k) == true)) { { dynamic l_c = this.at(l_k);
if ((((((l_x >= hxGet(l_c, 0)) && (l_y >= hxGet(l_c, 1))) && (l_x < ((hxGet(l_c, 0) + (2 * this.u)) + this.d))) && (l_y < ((hxGet(l_c, 1) + (2 * this.v)) + this.d))) && (hxField(hxGet(this.P, l_k), 'z') > l_bz))) { { (l_bz = hxField(hxGet(this.P, l_k), 'z'));
(l_i = l_k); } } } } } }
if ((l_i < 0)) { { (this.sel = (-1));
return null; } }
if (!(this.free(l_i, this.on) == true)) { { (this.no = l_i);
(this.noT = 0.4);
this.a.sound('miss', 0.5);
return null; } }
if ((this.sel == l_i)) { { (this.sel = (-1));
return null; } }
if (((this.sel >= 0) && (hxGet(this.kind, this.sel) == hxGet(this.kind, l_i)))) { { { { dynamic l_k__1 = this.sel;
dynamic l_c__1 = this.at(l_k__1);
(hxSet(this.on, l_k__1, false));
HxArr.push(this.fly, <String, dynamic>{'k': hxGet(this.kind, l_k__1), 'x': hxGet(l_c__1, 0), 'y': hxGet(l_c__1, 1), 't': 0}); }
{ dynamic l_k__2 = l_i;
dynamic l_c__2 = this.at(l_k__2);
(hxSet(this.on, l_k__2, false));
HxArr.push(this.fly, <String, dynamic>{'k': hxGet(this.kind, l_k__2), 'x': hxGet(l_c__2, 0), 'y': hxGet(l_c__2, 1), 't': 0}); } }
HxArr.push(this.hist, <String, dynamic>{'i': this.sel, 'j': l_i, 'k': null});
(this.sel = (-1));
this.a.sound('match', null);
if ((this.left() == 0)) { { dynamic l_s = hxInt(this.clockT);
dynamic l_t = this.p.verse('Psalms', 23, 2, 2);
this.finish(null, hxAdd(hxAdd(hxAdd(this.a.T('You solved the puzzle!', null), ' '), kg_U.clock(l_s)), (((l_t == null) || (l_t == '')) ? '' : hxAdd(hxAdd('\n\n“', l_t), '”'))), this.bestLine(l_s, true, (dynamic l_x__1) { return kg_U.clock(l_x__1); })); } } else { if ((this.pairs() == null)) { this.a.say(this.a.T('No pairs can be taken now. Press Shuffle to mix the tiles.', null), 4); } }
return null; } }
(this.sel = l_i);
this.a.sound('tap', 0.6); }
  dynamic hint() { dynamic l_q = this.pairs();
if ((this.ended == true)) { return null; }
if ((l_q == null)) { { this.a.say(this.a.T('No pairs can be taken now. Press Shuffle to mix the tiles.', null), null);
return null; } }
(this.glow = l_q);
(this.glowT = 2.4);
(this.sel = (-1));
this.a.sound('good', 0.5); }
  dynamic undo() { if (((this.ended == true) || (this.hist.length == 0))) { return null; }
dynamic l_x = HxArr.pop(this.hist);
if ((hxField(l_x, 'k') != null)) { (this.kind = hxField(l_x, 'k')); } else { { (hxSet(this.on, hxField(l_x, 'i'), true));
(hxSet(this.on, hxField(l_x, 'j'), true)); } }
(this.sel = (-1));
this.a.sound('tap', null); }
  dynamic mix() { if ((this.ended == true)) { return null; }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.P.length;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxGet(this.on, l_i) == true)) { HxArr.push(l_g, l_i); } } }
dynamic l_ix = l_g;
dynamic l_c = HxIntMap();
dynamic l_ks = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_ix.length)) { dynamic l_i__1 = hxGet(l_ix, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_n = ((l_c.exists(hxGet(this.kind, l_i__1)) == true) ? (l_c.get(hxGet(this.kind, l_i__1)) + 1) : 1);
l_c.set(hxGet(this.kind, l_i__1), l_n);
if ((hxMod(l_n, 2) == 0)) { HxArr.push(l_ks, hxGet(this.kind, l_i__1)); } } }
dynamic l_o = this.deal(l_ix, l_ks);
if ((l_o == null)) { { this.a.say(this.a.T('These tiles cannot all be matched any more. Press Undo, or start a new game.', null), 5);
return null; } }
HxArr.push(this.hist, <String, dynamic>{'i': 0, 'j': 0, 'k': HxArr.copy(this.kind)});
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_ix.length)) { dynamic l_i__2 = hxGet(l_ix, l_g__4);
(l_g__4 = l_g__4 + 1);
(hxSet(this.kind, l_i__2, l_o.get(l_i__2))); } }
(this.sel = (-1));
this.a.sound('shuffle', null); }
  void nw_kg_Tiles(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Cards extends kg_Puzzle {
  static dynamic suit(dynamic l_c) { return hxInt((l_c / 13)); }
  static dynamic rank(dynamic l_c) { return (hxMod(l_c, 13) + 1); }
  static dynamic red(dynamic l_c) { return (l_c >= 26); }
  static dynamic copy(dynamic l_s) { return HxJsonParser(HxJsonPrinter.print(l_s, null, null)).doParse(); }
  static dynamic INKS = <dynamic>[(-14729334), (-14717350), (-5035987), (-4168166)];
  dynamic s;
  dynamic hist = <dynamic>[];
  dynamic draw3 = false;
  dynamic maxP = 99;
  dynamic cw = 0.0;
  dynamic chh = 0.0;
  dynamic g = 0.0;
  dynamic ox = 0.0;
  dynamic oy = 0.0;
  dynamic X = kg_Fill.nil(52);
  dynamic Y = kg_Fill.nil(52);
  dynamic first = true;
  dynamic grab = null;
  dynamic gx = 0.0;
  dynamic gy = 0.0;
  dynamic sx = 0.0;
  dynamic sy = 0.0;
  dynamic mvd = false;
  dynamic glow = <dynamic>[];
  dynamic glowT = 0.0;
  dynamic auto = 0.0;
  dynamic tx = kg_Fill.nil(52);
  dynamic ty = kg_Fill.nil(52);
  dynamic make() { return 1; }
  dynamic ready() { (this.draw3 = (this.a.level != 'easy'));
(this.maxP = ((this.a.level == 'hard') ? 3 : 99));
dynamic l_best = null;
dynamic l_bv = (-1);
{ dynamic l_g = 0;
dynamic l_g__1 = ((this.a.level == 'easy') ? 24 : 1);
while ((l_g < l_g__1)) { dynamic l_t = hxPost(l_g, l_g = l_g + 1);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < 52)) { dynamic l_i = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, l_i); } }
dynamic l_k = kg_U.shuffle(l_g__2);
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
dynamic l_g__7 = 1;
while ((l_g__6 < l_g__7)) { dynamic l_r = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
HxArr.push(l_g__5, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__5);
dynamic l_g__8 = <dynamic>[];
{ dynamic l_g__9 = 0;
dynamic l_g__10 = 2;
while ((l_g__9 < l_g__10)) { dynamic l_r__1 = hxPost(l_g__9, l_g__9 = l_g__9 + 1);
HxArr.push(l_g__8, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__8);
dynamic l_g__11 = <dynamic>[];
{ dynamic l_g__12 = 0;
dynamic l_g__13 = 3;
while ((l_g__12 < l_g__13)) { dynamic l_r__2 = hxPost(l_g__12, l_g__12 = l_g__12 + 1);
HxArr.push(l_g__11, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__11);
dynamic l_g__14 = <dynamic>[];
{ dynamic l_g__15 = 0;
dynamic l_g__16 = 4;
while ((l_g__15 < l_g__16)) { dynamic l_r__3 = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
HxArr.push(l_g__14, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__14);
dynamic l_g__17 = <dynamic>[];
{ dynamic l_g__18 = 0;
dynamic l_g__19 = 5;
while ((l_g__18 < l_g__19)) { dynamic l_r__4 = hxPost(l_g__18, l_g__18 = l_g__18 + 1);
HxArr.push(l_g__17, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__17);
dynamic l_g__20 = <dynamic>[];
{ dynamic l_g__21 = 0;
dynamic l_g__22 = 6;
while ((l_g__21 < l_g__22)) { dynamic l_r__5 = hxPost(l_g__21, l_g__21 = l_g__21 + 1);
HxArr.push(l_g__20, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__20);
dynamic l_g__23 = <dynamic>[];
{ dynamic l_g__24 = 0;
dynamic l_g__25 = 7;
while ((l_g__24 < l_g__25)) { dynamic l_r__6 = hxPost(l_g__24, l_g__24 = l_g__24 + 1);
HxArr.push(l_g__23, HxArr.pop(l_k)); } }
HxArr.push(l_g__4, l_g__23); }
dynamic l_col = l_g__4;
dynamic l_g__26 = <dynamic>[];
{ dynamic l_g__27 = 0;
while ((l_g__27 < 52)) { dynamic l_i__1 = hxPost(l_g__27, l_g__27 = l_g__27 + 1);
HxArr.push(l_g__26, false); } }
dynamic l_up = l_g__26;
{ dynamic l_g__28 = 0;
while ((l_g__28 < l_col.length)) { dynamic l_c = hxGet(l_col, l_g__28);
(l_g__28 = l_g__28 + 1);
(hxSet(l_up, hxGet(l_c, (l_c.length - 1)), true)); } }
dynamic l_n = <String, dynamic>{'st': l_k, 'w': <dynamic>[], 'f': <dynamic>[<dynamic>[], <dynamic>[], <dynamic>[], <dynamic>[]], 't': l_col, 'up': l_up, 'ps': 1, 'mv': 0};
dynamic l_v = ((this.a.level == 'easy') ? this.trial(l_n) : 0);
if ((l_v > l_bv)) { { (l_bv = l_v);
(l_best = l_n); } }
if ((l_bv == 52)) { break; } } }
(this.s = l_best);
(this.first = true); }
  dynamic trial(dynamic l_n) { dynamic l_was = this.s;
dynamic l_h = this.hist;
(this.s = kg_Cards.copy(l_n));
dynamic l_quiet = 0;
dynamic l_tot = 0;
while (((l_quiet < 3) && (hxPost(l_tot, l_tot = l_tot + 1) < 400))) { dynamic l_m = this.best();
if ((l_m == null)) { { dynamic l_all = HxArr.concat(hxField(this.s, 'st'), hxField(this.s, 'w'));
dynamic l_hit = false;
{ dynamic l_g = 0;
while ((l_g < l_all.length)) { dynamic l_c = hxGet(l_all, l_g);
(l_g = l_g + 1);
dynamic l_to = this.target(l_c, true);
if ((l_to != null)) { { HxArr.remove(hxField(this.s, 'st'), l_c);
HxArr.remove(hxField(this.s, 'w'), l_c);
HxArr.push(hxField(this.s, 'w'), l_c);
this.put(<dynamic>[l_c], l_to);
(l_hit = true);
break; } } } }
if (!(l_hit == true)) { break; } } } else { this.put(hxField(l_m, 'l'), hxField(l_m, 'to')); } }
dynamic l_k = 0;
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.s, 'f');
while ((l_g__1 < l_g__2.length)) { dynamic l_f = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
(l_k = (l_k + l_f.length)); } }
(this.s = l_was);
(this.hist = l_h);
return l_k; }
  dynamic fits(dynamic l_c, dynamic l_col) { if ((l_col.length == 0)) { return ((hxMod(l_c, 13) + 1) == 13); }
dynamic l_t = hxGet(l_col, (l_col.length - 1));
if (((hxGet(hxField(this.s, 'up'), l_t) == true) && ((hxMod(l_t, 13) + 1) == ((hxMod(l_c, 13) + 1) + 1)))) { return ((l_t >= 26) != (l_c >= 26)); } else { return false; } }
  dynamic target(dynamic l_c, dynamic l_top) { if (((l_top == true) && (hxGet(hxField(this.s, 'f'), hxInt((l_c / 13))).length == ((hxMod(l_c, 13) + 1) - 1)))) { return <dynamic>[0, hxInt((l_c / 13))]; }
{ if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 0), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 0)) == true))) { return <dynamic>[1, 0]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 1), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 1)) == true))) { return <dynamic>[1, 1]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 2), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 2)) == true))) { return <dynamic>[1, 2]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 3), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 3)) == true))) { return <dynamic>[1, 3]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 4), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 4)) == true))) { return <dynamic>[1, 4]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 5), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 5)) == true))) { return <dynamic>[1, 5]; }
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), 6), l_c, null) < 0) && (this.fits(l_c, hxGet(hxField(this.s, 't'), 6)) == true))) { return <dynamic>[1, 6]; } }
return null; }
  dynamic best() { { dynamic l_g = 0;
while ((l_g < 7)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_c = hxGet(hxField(this.s, 't'), l_i);
if ((l_c.length == 0)) { continue; }
dynamic l_t = hxGet(l_c, (l_c.length - 1));
if ((hxGet(hxField(this.s, 'f'), hxInt((l_t / 13))).length == ((hxMod(l_t, 13) + 1) - 1))) { return <String, dynamic>{'l': <dynamic>[l_t], 'to': <dynamic>[0, hxInt((l_t / 13))]}; } } }
if ((hxField(this.s, 'w').length > 0)) { { dynamic l_t__1 = hxGet(hxField(this.s, 'w'), (hxField(this.s, 'w').length - 1));
if ((hxGet(hxField(this.s, 'f'), hxInt((l_t__1 / 13))).length == ((hxMod(l_t__1, 13) + 1) - 1))) { return <String, dynamic>{'l': <dynamic>[l_t__1], 'to': <dynamic>[0, hxInt((l_t__1 / 13))]}; } } }
{ dynamic l_g__1 = 0;
while ((l_g__1 < 7)) { dynamic l_i__1 = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_c__1 = hxGet(hxField(this.s, 't'), l_i__1);
dynamic l_k = 0;
while (((l_k < l_c__1.length) && !(hxGet(hxField(this.s, 'up'), hxGet(l_c__1, l_k)) == true))) { (l_k = l_k + 1); }
if (((l_k >= l_c__1.length) || ((l_k == 0) && ((hxMod(hxGet(l_c__1, 0), 13) + 1) == 13)))) { continue; }
{ dynamic l_g__2 = 0;
while ((l_g__2 < 7)) { dynamic l_j = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((((l_j != l_i__1) && (this.fits(hxGet(l_c__1, l_k), hxGet(hxField(this.s, 't'), l_j)) == true)) && ((l_k > 0) || (hxGet(hxField(this.s, 't'), l_j).length > 0)))) { return <String, dynamic>{'l': HxArr.slice(l_c__1, l_k, null), 'to': <dynamic>[1, l_j]}; } } } } }
if ((hxField(this.s, 'w').length > 0)) { { dynamic l_t__2 = hxGet(hxField(this.s, 'w'), (hxField(this.s, 'w').length - 1));
{ if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 0)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 0]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 1)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 1]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 2)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 2]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 3)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 3]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 4)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 4]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 5)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 5]}; }
if ((this.fits(l_t__2, hxGet(hxField(this.s, 't'), 6)) == true)) { return <String, dynamic>{'l': <dynamic>[l_t__2], 'to': <dynamic>[1, 6]}; } } } }
return null; }
  dynamic put(dynamic l_l, dynamic l_to) { HxArr.remove(hxField(this.s, 'w'), hxGet(l_l, 0));
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 't');
while ((l_g < l_g__1.length)) { dynamic l_c = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_i = HxArr.indexOf(l_c, hxGet(l_l, 0), null);
if ((l_i >= 0)) { { HxArr.splice(l_c, l_i, (l_c.length - l_i));
if ((l_c.length > 0)) { (hxSet(hxField(this.s, 'up'), hxGet(l_c, (l_c.length - 1)), true)); } } } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.s, 'f');
while ((l_g__2 < l_g__3.length)) { dynamic l_f = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
HxArr.remove(l_f, hxGet(l_l, 0)); } }
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_l.length)) { dynamic l_c__1 = hxGet(l_l, l_g__4);
(l_g__4 = l_g__4 + 1);
HxArr.push(((hxGet(l_to, 0) == 0) ? hxGet(hxField(this.s, 'f'), hxGet(l_to, 1)) : hxGet(hxField(this.s, 't'), hxGet(l_to, 1))), l_c__1);
(hxSet(hxField(this.s, 'up'), l_c__1, true)); } }
hxPost(hxField(this.s, 'mv'), hxPut(this.s, 'mv', hxField(this.s, 'mv') + 1)); }
  dynamic snap() { HxArr.push(this.hist, HxJsonPrinter.print(this.s, null, null));
if ((this.hist.length > 300)) { HxArr.shift(this.hist); } }
  dynamic help() { return this.a.T(((this.draw3 == true) ? 'Build the four piles at the top from Alpha to King, each of one sign. In the columns, put cards in descending order, dark on red. Three cards are turned over at a time.' : 'Build the four piles at the top from Alpha to King, each of one sign. In the columns, put cards in descending order, dark on red. One card is turned over at a time.'), null); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
if ((this.glowT > 0)) { { (this.glowT = (this.glowT - l_dt));
(l_m = true); } }
dynamic l_k = (1 - HxMath.exp(((-15) * l_dt)));
{ dynamic l_g = 0;
while ((l_g < 52)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if (((this.grab != null) && (HxArr.indexOf(this.grab, l_i, null) >= 0))) { continue; }
dynamic l_x = (hxGet(this.tx, l_i) - hxGet(this.X, l_i));
dynamic l_y = (hxGet(this.ty, l_i) - hxGet(this.Y, l_i));
if ((((l_x * l_x) + (l_y * l_y)) > 0.4)) { { (hxSet(this.X, l_i, (hxGet(this.X, l_i) + (l_x * l_k))));
(hxSet(this.Y, l_i, (hxGet(this.Y, l_i) + (l_y * l_k))));
(l_m = true); } } else { { (hxSet(this.X, l_i, hxGet(this.tx, l_i)));
(hxSet(this.Y, l_i, hxGet(this.ty, l_i))); } } } }
if ((!(this.ended == true) && (this.allUp() == true))) { { (this.auto = (this.auto + l_dt));
if ((this.auto > 0.13)) { { (this.auto = 0);
dynamic l_b = this.best();
if (((l_b != null) && (hxGet(hxField(l_b, 'to'), 0) == 0))) { { this.put(hxField(l_b, 'l'), hxField(l_b, 'to'));
this.a.sound('card', 0.5);
this.done(); } } else { if (((hxField(this.s, 'w').length + hxField(this.s, 'st').length) > 0)) { { dynamic l_z = HxArr.concat(hxField(this.s, 'st'), hxField(this.s, 'w'));
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_z.length)) { dynamic l_c = hxGet(l_z, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxGet(hxField(this.s, 'f'), hxInt((l_c / 13))).length == ((hxMod(l_c, 13) + 1) - 1))) { { HxArr.remove(hxField(this.s, 'st'), l_c);
HxArr.remove(hxField(this.s, 'w'), l_c);
HxArr.push(hxField(this.s, 'w'), l_c);
this.put(<dynamic>[l_c], <dynamic>[0, hxInt((l_c / 13))]);
this.a.sound('card', 0.5);
this.done();
break; } } } } } } } } }
(l_m = true); } }
if (!(super.step(l_dt) == true)) { return l_m; } else { return true; } }
  dynamic allUp() { { dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 't');
while ((l_g < l_g__1.length)) { dynamic l_c = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_c.length)) { dynamic l_k = hxGet(l_c, l_g__2);
(l_g__2 = l_g__2 + 1);
if (!(hxGet(hxField(this.s, 'up'), l_k) == true)) { return false; } } } } }
if (((hxField(this.s, 'st').length + hxField(this.s, 'w').length) != 0)) { return (this.a.level == 'easy'); } else { return true; } }
  dynamic place() { { dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 'st').length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_c = hxGet(hxField(this.s, 'st'), l_i);
(hxSet(this.tx, l_c, (this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g)))));
(hxSet(this.ty, l_c, this.oy)); } } }
dynamic l_n = hxField(this.s, 'w').length;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_n;
while ((l_g__2 < l_g__3)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_k = ((this.draw3 == true) ? kg_U.clampI((l_i__1 - ((l_n > 3) ? (l_n - 3) : 0)), 0, 2) : 0);
{ dynamic l_c__1 = hxGet(hxField(this.s, 'w'), l_i__1);
(hxSet(this.tx, l_c__1, ((this.ox + (((this.a.rtl == true) ? 5 : 1) * (this.cw + this.g))) + ((((this.a.rtl == true) ? (-l_k) : l_k) * this.cw) * 0.24))));
(hxSet(this.ty, l_c__1, this.oy)); } } }
{ { dynamic l_g__4 = 0;
dynamic l_g__5 = hxGet(hxField(this.s, 'f'), 0);
while ((l_g__4 < l_g__5.length)) { dynamic l_c__2 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
{ dynamic l_i__2 = 3;
(hxSet(this.tx, l_c__2, (this.ox + (((this.a.rtl == true) ? (6 - l_i__2) : l_i__2) * (this.cw + this.g)))));
(hxSet(this.ty, l_c__2, this.oy)); } } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = hxGet(hxField(this.s, 'f'), 1);
while ((l_g__6 < l_g__7.length)) { dynamic l_c__3 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
{ dynamic l_i__3 = 4;
(hxSet(this.tx, l_c__3, (this.ox + (((this.a.rtl == true) ? (6 - l_i__3) : l_i__3) * (this.cw + this.g)))));
(hxSet(this.ty, l_c__3, this.oy)); } } }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = hxGet(hxField(this.s, 'f'), 2);
while ((l_g__8 < l_g__9.length)) { dynamic l_c__4 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
{ dynamic l_i__4 = 5;
(hxSet(this.tx, l_c__4, (this.ox + (((this.a.rtl == true) ? (6 - l_i__4) : l_i__4) * (this.cw + this.g)))));
(hxSet(this.ty, l_c__4, this.oy)); } } }
{ dynamic l_g__10 = 0;
dynamic l_g__11 = hxGet(hxField(this.s, 'f'), 3);
while ((l_g__10 < l_g__11.length)) { dynamic l_c__5 = hxGet(l_g__11, l_g__10);
(l_g__10 = l_g__10 + 1);
{ dynamic l_i__5 = 6;
(hxSet(this.tx, l_c__5, (this.ox + (((this.a.rtl == true) ? (6 - l_i__5) : l_i__5) * (this.cw + this.g)))));
(hxSet(this.ty, l_c__5, this.oy)); } } } }
{ dynamic l_g__12 = 0;
while ((l_g__12 < 7)) { dynamic l_c__6 = hxPost(l_g__12, l_g__12 = l_g__12 + 1);
dynamic l_y = ((this.oy + this.chh) + (this.g * 2));
dynamic l_l = hxGet(hxField(this.s, 't'), l_c__6);
dynamic l_dn = 0;
dynamic l_up = 0;
{ dynamic l_g__13 = 0;
while ((l_g__13 < l_l.length)) { dynamic l_k__1 = hxGet(l_l, l_g__13);
(l_g__13 = l_g__13 + 1);
if ((hxGet(hxField(this.s, 'up'), l_k__1) == true)) { (l_up = l_up + 1); } else { (l_dn = l_dn + 1); } } }
dynamic l_room = ((((this.a.h - this.a.bottom) - 60) - l_y) - this.chh);
dynamic l_ud = kg_U.min((this.chh * 0.3), ((l_up > 1) ? ((l_room - ((l_dn * this.chh) * 0.11)) / (l_up - 1)) : 99));
dynamic l_dd = kg_U.min((this.chh * 0.12), 12);
{ dynamic l_g__14 = 0;
while ((l_g__14 < l_l.length)) { dynamic l_k__2 = hxGet(l_l, l_g__14);
(l_g__14 = l_g__14 + 1);
{ (hxSet(this.tx, l_k__2, (this.ox + (((this.a.rtl == true) ? (6 - l_c__6) : l_c__6) * (this.cw + this.g)))));
(hxSet(this.ty, l_k__2, l_y)); }
(l_y = (l_y + ((hxGet(hxField(this.s, 'up'), l_k__2) == true) ? l_ud : l_dd))); } } } }
if ((this.first == true)) { { (this.first = false);
{ dynamic l_g__15 = 0;
while ((l_g__15 < 52)) { dynamic l_i__6 = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
(hxSet(this.X, l_i__6, (this.a.w / 2)));
(hxSet(this.Y, l_i__6, (this.a.h + 40))); } }
this.a.sound('shuffle', null); } } }
  dynamic set(dynamic l_c, dynamic l_x, dynamic l_y) { (hxSet(this.tx, l_c, l_x));
(hxSet(this.ty, l_c, l_y)); }
  dynamic col(dynamic l_i) { return (this.ox + (((this.a.rtl == true) ? (6 - l_i) : l_i) * (this.cw + this.g))); }
  dynamic sign(dynamic l_k, dynamic l_x, dynamic l_y, dynamic l_r) { dynamic l_c = hxGet(kg_Cards.INKS, l_k);
if ((l_k == 0)) { { dynamic l_t = (l_r * 0.2);
this.a.box((l_x - (l_t / 2)), (l_y - l_r), l_t, (l_r * 2), 0, l_c);
this.a.box((l_x - (l_r * 0.34)), (l_y - (l_r * 0.72)), (l_r * 0.68), (l_t * 0.9), 0, l_c);
this.a.box((l_x - (l_r * 0.64)), (l_y - (l_r * 0.38)), (l_r * 1.28), l_t, 0, l_c);
this.a.poly(<dynamic>[(l_x - (l_r * 0.42)), (l_y + (l_r * 0.26)), (l_x + (l_r * 0.42)), (l_y + (l_r * 0.54)), (l_x + (l_r * 0.42)), ((l_y + (l_r * 0.54)) + l_t), (l_x - (l_r * 0.42)), ((l_y + (l_r * 0.26)) + l_t)], l_c); } } else { if ((l_k == 1)) { { this.p.begin();
this.p.to((l_x - l_r), l_y);
this.p.quad((l_x - (l_r * 0.2)), (l_y - (l_r * 0.85)), (l_x + (l_r * 0.5)), l_y);
this.p.quad((l_x - (l_r * 0.2)), (l_y + (l_r * 0.85)), (l_x - l_r), l_y);
this.p.close();
this.p.fill(l_c, false);
this.a.poly(<dynamic>[(l_x + (l_r * 0.3)), l_y, (l_x + l_r), (l_y - (l_r * 0.55)), (l_x + (l_r * 0.82)), l_y, (l_x + l_r), (l_y + (l_r * 0.55))], l_c); } } else { if ((l_k == 2)) { { this.p.begin();
this.p.to((l_x - l_r), (l_y + (l_r * 0.4)));
this.p.quad(l_x, (l_y + l_r), (l_x + (l_r * 0.5)), (l_y + (l_r * 0.1)));
this.p.quad((l_x + (l_r * 0.6)), (l_y - (l_r * 0.1)), (l_x + l_r), (l_y - (l_r * 0.2)));
this.p.quad((l_x + (l_r * 0.6)), (l_y - (l_r * 0.75)), (l_x + (l_r * 0.25)), (l_y - (l_r * 0.3)));
this.p.quad((l_x - (l_r * 0.1)), (l_y - l_r), (l_x - (l_r * 0.8)), (l_y - (l_r * 0.85)));
this.p.quad((l_x - (l_r * 0.7)), (l_y - (l_r * 0.1)), (l_x - (l_r * 0.2)), (l_y + (l_r * 0.15)));
this.p.close();
this.p.fill(l_c, false); } } else { { dynamic l_l = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 10)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_z = ((hxMod(l_i, 2) == 0) ? l_r : (l_r * 0.42));
dynamic l_an = (((l_i * 3.141592653589793) / 5) - 1.57079632679489656);
HxArr.push(l_l, (l_x + (HxMath.cos(l_an) * l_z)));
HxArr.push(l_l, (l_y + (HxMath.sin(l_an) * l_z))); } }
this.a.poly(l_l, l_c); } } } } }
  dynamic card(dynamic l_c, dynamic l_x, dynamic l_y, [dynamic l_lift]) { l_lift ??= false; dynamic l_r = (this.cw * 0.09);
this.a.box((l_x + ((l_lift == true) ? 4 : 1)), (l_y + ((l_lift == true) ? 7 : 2)), this.cw, this.chh, l_r, ((l_lift == true) ? 1711276032 : 1073741824));
if ((!(hxGet(hxField(this.s, 'up'), l_c) == true) && (HxArr.indexOf(hxField(this.s, 'w'), l_c, null) < 0))) { { this.a.shade(l_x, l_y, this.cw, this.chh, l_r, (-9814112), (-13164438));
this.a.edge((l_x + 2.5), (l_y + 2.5), (this.cw - 5), (this.chh - 5), (l_r * 0.7), (-856506034), 1.3);
this.a.ring((l_x + (this.cw / 2)), (l_y + (this.chh / 2)), (this.cw * 0.24), (-1426931378), 1.3);
this.sign(0, (l_x + (this.cw / 2)), (l_y + (this.chh / 2)), (this.cw * 0.15));
return null; } }
dynamic l_n = (hxMod(l_c, 13) + 1);
dynamic l_k = hxInt((l_c / 13));
dynamic l_i = hxGet(kg_Cards.INKS, l_k);
dynamic l_t = ((l_n == 1) ? 'Α' : ((l_n == 11) ? '🐑' : ((l_n == 12) ? '📜' : ((l_n == 13) ? '👑' : hxAdd('', l_n)))));
this.a.box(l_x, l_y, this.cw, this.chh, l_r, (-1039));
dynamic l_tmp = this.a;
dynamic l_tmp__1 = this.cw;
dynamic l_tmp__2 = this.chh;
dynamic l_tmp__3 = ((this.glowT > 0) && (HxArr.indexOf(this.glow, l_c, null) >= 0));
dynamic l_tmp__4 = ((this.glowT > 0) && (HxArr.indexOf(this.glow, l_c, null) >= 0));
l_tmp.edge(l_x, l_y, l_tmp__1, l_tmp__2, l_r, ((l_tmp__3 == true) ? (-16732064) : 1720741952), ((l_tmp__4 == true) ? 3 : 1));
this.a.txt(l_t, (l_x + (this.cw * 0.24)), (l_y + (this.chh * 0.15)), (this.cw * ((l_n > 10) ? 0.28 : 0.36)), l_i, true, null, null);
this.sign(l_k, (l_x + (this.cw * 0.73)), (l_y + (this.chh * 0.15)), (this.cw * 0.13));
if ((l_n > 10)) { this.a.txt(l_t, (l_x + (this.cw / 2)), (l_y + (this.chh * 0.6)), (this.cw * 0.6), l_i, null, null, null); } else { if ((l_n == 1)) { this.a.txt('Α', (l_x + (this.cw * 0.5)), (l_y + (this.chh * 0.6)), (this.cw * 0.62), l_i, true, null, null); } else { this.sign(l_k, (l_x + (this.cw / 2)), (l_y + (this.chh * 0.62)), (this.cw * 0.28)); } } }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-13865131), (-15912154));
dynamic l_tp = this.head(hxAdd(hxAdd('🃏 ', hxField(this.s, 'mv')), ((this.maxP < 99) ? hxAdd('  ↻ ', (this.maxP - hxField(this.s, 'ps'))) : '')), l_w, null);
(this.g = kg_U.max(4, (l_w * 0.012)));
(this.cw = kg_U.min(kg_U.min(((l_w - (this.g * 8)) / 7), 104), ((((l_h - l_tp) - this.a.bottom) - 70) / 3.4)));
(this.chh = (this.cw * 1.42));
(this.ox = (((l_w - (this.cw * 7)) - (this.g * 6)) / 2));
(this.oy = (l_tp + 2));
this.place();
{ { dynamic l_i = 3;
this.a.box((this.ox + (((this.a.rtl == true) ? (6 - l_i) : l_i) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 855638016);
dynamic l_i__1 = 3;
this.a.edge((this.ox + (((this.a.rtl == true) ? (6 - l_i__1) : l_i__1) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 1728053247, 1.3);
this.p.save();
this.p.alpha(0.35);
dynamic l_i__2 = 3;
this.sign(0, ((this.ox + (((this.a.rtl == true) ? (6 - l_i__2) : l_i__2) * (this.cw + this.g))) + (this.cw / 2)), (this.oy + (this.chh / 2)), (this.cw * 0.26));
this.p.restore(); }
{ dynamic l_i__3 = 4;
this.a.box((this.ox + (((this.a.rtl == true) ? (6 - l_i__3) : l_i__3) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 855638016);
dynamic l_i__4 = 4;
this.a.edge((this.ox + (((this.a.rtl == true) ? (6 - l_i__4) : l_i__4) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 1728053247, 1.3);
this.p.save();
this.p.alpha(0.35);
dynamic l_i__5 = 4;
this.sign(1, ((this.ox + (((this.a.rtl == true) ? (6 - l_i__5) : l_i__5) * (this.cw + this.g))) + (this.cw / 2)), (this.oy + (this.chh / 2)), (this.cw * 0.26));
this.p.restore(); }
{ dynamic l_i__6 = 5;
this.a.box((this.ox + (((this.a.rtl == true) ? (6 - l_i__6) : l_i__6) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 855638016);
dynamic l_i__7 = 5;
this.a.edge((this.ox + (((this.a.rtl == true) ? (6 - l_i__7) : l_i__7) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 1728053247, 1.3);
this.p.save();
this.p.alpha(0.35);
dynamic l_i__8 = 5;
this.sign(2, ((this.ox + (((this.a.rtl == true) ? (6 - l_i__8) : l_i__8) * (this.cw + this.g))) + (this.cw / 2)), (this.oy + (this.chh / 2)), (this.cw * 0.26));
this.p.restore(); }
{ dynamic l_i__9 = 6;
this.a.box((this.ox + (((this.a.rtl == true) ? (6 - l_i__9) : l_i__9) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 855638016);
dynamic l_i__10 = 6;
this.a.edge((this.ox + (((this.a.rtl == true) ? (6 - l_i__10) : l_i__10) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 1728053247, 1.3);
this.p.save();
this.p.alpha(0.35);
dynamic l_i__11 = 6;
this.sign(3, ((this.ox + (((this.a.rtl == true) ? (6 - l_i__11) : l_i__11) * (this.cw + this.g))) + (this.cw / 2)), (this.oy + (this.chh / 2)), (this.cw * 0.26));
this.p.restore(); } }
this.a.edge((this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g))), this.oy, this.cw, this.chh, (this.cw * 0.09), 1728053247, 1.3);
if ((hxField(this.s, 'st').length == 0)) { this.a.txt((((hxField(this.s, 'w').length > 0) && (hxField(this.s, 'ps') < this.maxP)) ? '↻' : '·'), ((this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g))) + (this.cw / 2)), (this.oy + (this.chh / 2)), (this.cw * 0.5), (-1426063361), true, null, null); }
{ this.a.edge((this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 5 : 1) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 4 : 2) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 3 : 3) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 2 : 4) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 1 : 5) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3);
this.a.edge((this.ox + (((this.a.rtl == true) ? 0 : 6) * (this.cw + this.g))), ((this.oy + this.chh) + (this.g * 2)), this.cw, this.chh, (this.cw * 0.09), 1157627903, 1.3); }
dynamic l_show; l_show = (dynamic l_l, [dynamic l_last]) { l_last ??= 999; dynamic l_g = ((l_l.length > l_last) ? (l_l.length - l_last) : 0);
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i__12 = hxPost(l_g, l_g = l_g + 1);
if (((l_gthis.grab == null) || (HxArr.indexOf(l_gthis.grab, hxGet(l_l, l_i__12), null) < 0))) { l_gthis.card(hxGet(l_l, l_i__12), hxGet(l_gthis.X, hxGet(l_l, l_i__12)), hxGet(l_gthis.Y, hxGet(l_l, l_i__12)), null); } } };
l_show(hxField(this.s, 'st'), 2);
l_show(hxField(this.s, 'w'), 5);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.s, 'f');
while ((l_g__2 < l_g__3.length)) { dynamic l_f = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
l_show(l_f, 3); } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxField(this.s, 't');
while ((l_g__4 < l_g__5.length)) { dynamic l_t = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
l_show(l_t, null); } }
if ((this.grab != null)) { { dynamic l_g__6 = 0;
dynamic l_g__7 = this.grab;
while ((l_g__6 < l_g__7.length)) { dynamic l_c = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
this.card(l_c, hxGet(this.X, l_c), hxGet(this.Y, l_c), true); } } }
dynamic l_z = kg_U.min(((l_w - 22) / 2), 200);
dynamic l_y = ((l_h - this.a.bottom) - 50);
this.a.btn(hxAdd('💡 ', this.a.T('Hint', null)), (((l_w / 2) - l_z) - 3), l_y, l_z, 42, this.hint, false, null);
this.a.btn(hxAdd('↶ ', this.a.T('Undo', null)), ((l_w / 2) + 3), l_y, l_z, 42, this.undo, false, null); }
  dynamic down(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if ((this.ended == true)) { return null; }
(this.sx = l_x);
(this.sy = l_y);
(this.mvd = false);
if (((((l_x >= (this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g)))) && (l_x < ((this.ox + (((this.a.rtl == true) ? 6 : 0) * (this.cw + this.g))) + this.cw))) && (l_y >= this.oy)) && (l_y < (this.oy + this.chh)))) { { this.turnOver();
return null; } }
dynamic l_inC; l_inC = (dynamic l_c) { if ((((l_x >= hxGet(l_gthis.X, l_c)) && (l_x < (hxGet(l_gthis.X, l_c) + l_gthis.cw))) && (l_y >= hxGet(l_gthis.Y, l_c)))) { return (l_y < (hxGet(l_gthis.Y, l_c) + l_gthis.chh)); } else { return false; } };
dynamic l_l = null;
if (((hxField(this.s, 'w').length > 0) && (l_inC(hxGet(hxField(this.s, 'w'), (hxField(this.s, 'w').length - 1))) == true))) { (l_l = <dynamic>[hxGet(hxField(this.s, 'w'), (hxField(this.s, 'w').length - 1))]); }
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 'f');
while ((l_g < l_g__1.length)) { dynamic l_f = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((l_f.length > 0) && (l_inC(hxGet(l_f, (l_f.length - 1))) == true))) { (l_l = <dynamic>[hxGet(l_f, (l_f.length - 1))]); } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.s, 't');
while ((l_g__2 < l_g__3.length)) { dynamic l_t = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_i = (l_t.length - 1);
while ((l_i >= 0)) { if ((l_inC(hxGet(l_t, l_i)) == true)) { { if ((hxGet(hxField(this.s, 'up'), hxGet(l_t, l_i)) == true)) { (l_l = HxArr.slice(l_t, l_i, null)); }
break; } }
(l_i = l_i - 1); } } }
if ((l_l != null)) { { (this.grab = l_l);
(this.gx = (l_x - hxGet(this.X, hxGet(l_l, 0))));
(this.gy = (l_y - hxGet(this.Y, hxGet(l_l, 0)))); } } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.grab == null)) { return null; }
if ((kg_U.hyp((l_x - this.sx), (l_y - this.sy)) > 8)) { (this.mvd = true); }
if ((this.mvd == true)) { { dynamic l_g = 0;
dynamic l_g__1 = this.grab.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
(hxSet(this.X, hxGet(this.grab, l_i), (l_x - this.gx)));
(hxSet(this.Y, hxGet(this.grab, l_i), ((l_y - this.gy) + ((l_i * this.chh) * 0.28)))); } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.grab == null)) { return null; }
dynamic l_l = this.grab;
(this.grab = null);
if (!(this.mvd == true)) { { dynamic l_to = this.target(hxGet(l_l, 0), (l_l.length == 1));
dynamic l_inF = false;
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 'f');
while ((l_g < l_g__1.length)) { dynamic l_f = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((HxArr.indexOf(l_f, hxGet(l_l, 0), null) >= 0)) { (l_inF = true); } } }
if (((l_to != null) && !((l_inF == true) && (hxGet(l_to, 0) == 0)))) { { this.snap();
this.put(l_l, l_to);
this.a.sound('card', null);
this.done(); } } else { this.a.sound('tap', 0.4); }
return null; } }
dynamic l_cx = (hxGet(this.X, hxGet(l_l, 0)) + (this.cw / 2));
dynamic l_cy = (hxGet(this.Y, hxGet(l_l, 0)) + (this.chh * 0.3));
dynamic l_b = null;
dynamic l_bd = 1e9;
if (((l_l.length == 1) && (hxGet(hxField(this.s, 'f'), hxInt((hxGet(l_l, 0) / 13))).length == ((hxMod(hxGet(l_l, 0), 13) + 1) - 1)))) { { dynamic l_i = (3 + hxInt((hxGet(l_l, 0) / 13)));
dynamic l_d = kg_U.hyp((((this.ox + (((this.a.rtl == true) ? (6 - l_i) : l_i) * (this.cw + this.g))) + (this.cw / 2)) - l_cx), ((this.oy + (this.chh / 2)) - l_cy));
if ((l_d < (this.chh * 1.1))) { { (l_bd = l_d);
(l_b = <dynamic>[0, hxInt((hxGet(l_l, 0) / 13))]); } } } }
{ dynamic l_g__2 = 0;
while ((l_g__2 < 7)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((HxArr.indexOf(hxGet(hxField(this.s, 't'), l_i__1), hxGet(l_l, 0), null) < 0) && (this.fits(hxGet(l_l, 0), hxGet(hxField(this.s, 't'), l_i__1)) == true))) { { dynamic l_d__1 = HxMath.abs((((this.ox + (((this.a.rtl == true) ? (6 - l_i__1) : l_i__1) * (this.cw + this.g))) + (this.cw / 2)) - l_cx));
if ((((l_d__1 < (this.cw * 0.8)) && (l_cy > (this.oy + (this.chh * 0.8)))) && (l_d__1 < l_bd))) { { (l_bd = l_d__1);
(l_b = <dynamic>[1, l_i__1]); } } } } } }
if ((l_b != null)) { { this.snap();
this.put(l_l, l_b);
this.a.sound('card', null);
this.done(); } } else { this.a.sound('flip', 0.5); } }
  dynamic turnOver() { if ((hxField(this.s, 'st').length == 0)) { { if (((hxField(this.s, 'w').length == 0) || (hxField(this.s, 'ps') >= this.maxP))) { { this.a.sound('miss', 0.5);
return null; } }
this.snap();
hxPost(hxField(this.s, 'ps'), hxPut(this.s, 'ps', hxField(this.s, 'ps') + 1));
(hxPut(this.s, 'st', hxField(this.s, 'w')));
HxArr.reverse(hxField(this.s, 'st'));
(hxPut(this.s, 'w', <dynamic>[]));
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 'st');
while ((l_g < l_g__1.length)) { dynamic l_c = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxSet(hxField(this.s, 'up'), l_c, false)); } }
hxPost(hxField(this.s, 'mv'), hxPut(this.s, 'mv', hxField(this.s, 'mv') + 1));
this.a.sound('shuffle', null);
return null; } }
this.snap();
{ dynamic l_g__2 = 0;
dynamic l_g__3 = ((this.draw3 == true) ? 3 : 1);
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((hxField(this.s, 'st').length > 0)) { { dynamic l_c__1 = HxArr.pop(hxField(this.s, 'st'));
(hxSet(hxField(this.s, 'up'), l_c__1, true));
HxArr.push(hxField(this.s, 'w'), l_c__1); } } } }
hxPost(hxField(this.s, 'mv'), hxPut(this.s, 'mv', hxField(this.s, 'mv') + 1));
this.a.sound('flip', null); }
  dynamic undo() { if (((this.ended == true) || (this.hist.length == 0))) { return null; }
(this.s = HxJsonParser(HxArr.pop(this.hist)).doParse());
this.a.sound('flip', null); }
  dynamic hint() { if ((this.ended == true)) { return null; }
dynamic l_b = this.best();
(this.glowT = 2.2);
if ((l_b != null)) { { (this.glow = <dynamic>[hxGet(hxField(l_b, 'l'), 0)]);
dynamic l_t = ((hxGet(hxField(l_b, 'to'), 0) == 0) ? hxGet(hxField(this.s, 'f'), hxGet(hxField(l_b, 'to'), 1)) : hxGet(hxField(this.s, 't'), hxGet(hxField(l_b, 'to'), 1)));
if ((l_t.length > 0)) { HxArr.push(this.glow, hxGet(l_t, (l_t.length - 1))); } } } else { { (this.glow = ((hxField(this.s, 'st').length > 0) ? <dynamic>[hxGet(hxField(this.s, 'st'), (hxField(this.s, 'st').length - 1))] : <dynamic>[]));
this.a.say(this.a.T((((hxField(this.s, 'st').length > 0) || ((hxField(this.s, 'w').length > 0) && (hxField(this.s, 'ps') < this.maxP))) ? 'Turn over a card' : 'No move is possible.'), null), null); } }
this.a.sound('good', 0.5); }
  dynamic done() { dynamic l_n = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.s, 'f');
while ((l_g < l_g__1.length)) { dynamic l_f = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_n = (l_n + l_f.length)); } }
if ((l_n == 52)) { { dynamic l_t = hxInt(this.clockT);
this.finish(null, hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('You solved the puzzle!', null), ' '), kg_U.clock(l_t)), ' · '), this.a.T('Moves: {0}', <dynamic>[hxField(this.s, 'mv')])), this.bestLine(l_t, true, (dynamic l_x) { return kg_U.clock(l_x); })); } } }
  void nw_kg_Cards(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_SolitaireG extends kg_Game {
  dynamic g;
  dynamic start() { dynamic l_k = this.p.get('solkind');
if (((l_k == null) || (l_k == ''))) { this.choose(); } else { this.go(l_k); } }
  dynamic choose() { dynamic l_gthis = this;
this.a.show('🃏', this.a.T('Solitaire', null), this.a.T('Bible Tiles (Mahjong) or Bible Cards: you choose', null), <dynamic>[<String, dynamic>{'t': hxAdd('🀄 ', this.a.T('Bible Tiles', null)), 'f': () { l_gthis.go('tiles'); }, 'main': true}, <String, dynamic>{'t': hxAdd('🃏 ', this.a.T('Bible Cards', null)), 'f': () { l_gthis.go('cards'); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic go(dynamic l_k) { this.p.set('solkind', l_k);
this.a.shut();
(this.g = ((l_k == 'cards') ? (kg_Cards()..nw_kg_Cards(this.a, null, null)) : (kg_Tiles()..nw_kg_Tiles(this.a, null, null))));
(this.g.id = hxAdd('solitaire-', l_k));
this.g.start(); }
  dynamic menu() { dynamic l_gthis = this;
return <dynamic>[<String, dynamic>{'t': hxAdd('🀄 ', this.a.T('Bible Tiles', null)), 'f': () { l_gthis.go('tiles'); }}, <String, dynamic>{'t': hxAdd('🃏 ', this.a.T('Bible Cards', null)), 'f': () { l_gthis.go('cards'); }}]; }
  dynamic step(dynamic l_dt) { if ((this.g == null)) { return false; }
(this.over = this.g.ended);
return this.g.step(l_dt); }
  dynamic draw(dynamic l_w, dynamic l_h) { if ((this.g != null)) { this.g.draw(l_w, l_h); } else { this.a.shade(0, 0, l_w, l_h, 0, (-13865131), (-15912154)); } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.g != null)) { this.g.down(l_x, l_y); } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.g != null)) { this.g.move(l_x, l_y); } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.g != null)) { this.g.up(l_x, l_y); } }
  dynamic help() { if ((this.g == null)) { return ''; } else { return this.g.help(); } }
  void nw_kg_SolitaireG(dynamic l_a) { nw_kg_Game(l_a); }
}
class kg_Pic extends kg_Puzzle {
  dynamic n = 3;
  dynamic o;
  dynamic im = '';
  dynamic moves = 0;
  dynamic sel = (-1);
  dynamic grab = (-1);
  dynamic gx = 0.0;
  dynamic gy = 0.0;
  dynamic ox = 0.0;
  dynamic oy = 0.0;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic W = 0.0;
  dynamic H = 0.0;
  dynamic peek = 0.0;
  dynamic sl = <dynamic>[];
  dynamic make() { (this.n = ((this.a.level == 'easy') ? 3 : ((this.a.level == 'medium') ? 4 : 6)));
dynamic l_last = HxStd.parseInt(hxAdd('0', this.p.get('picpuz')));
dynamic l_k = kg_U.ri(0, 14);
if ((l_k >= l_last)) { (l_k = l_k + 1); }
this.p.set('picpuz', hxAdd('', l_k));
(this.im = hxAdd(hxAdd('pic/', l_k), '.jpg'));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = (this.n * this.n);
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, l_i); } }
(this.o = kg_U.shuffle(l_g));
while (true) { dynamic l_s = 0;
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.o.length;
while ((l_g__3 < l_g__4)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if ((hxGet(this.o, l_i__1) == l_i__1)) { (l_s = l_s + 1); } } }
if ((l_s <= hxInt(((this.n * this.n) / 4)))) { break; }
(this.o = kg_U.shuffle(this.o)); }
return 1; }
  dynamic help() { return this.a.T('Tap two pieces to swap them (or drag one onto another) until the picture is whole.', null); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
if ((this.peek > 0)) { { (this.peek = (this.peek - l_dt));
(l_m = true); } }
{ dynamic l_g = 0;
dynamic l_g__1 = this.sl;
while ((l_g < l_g__1.length)) { dynamic l_s = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxSet(l_s, 2, (hxGet(l_s, 2) + (l_dt * 5))));
(l_m = true); } }
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.sl;
while ((l_g__3 < l_g__4.length)) { dynamic l_s__1 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxGet(l_s__1, 2) < 1)) { HxArr.push(l_g__2, l_s__1); } } }
(this.sl = l_g__2);
if (!((super.step(l_dt) == true) || (l_m == true))) { return (this.grab >= 0); } else { return true; } }
  dynamic cx = 0.0;
  dynamic cwid = 0.0;
  dynamic piece(dynamic l_k, dynamic l_x, dynamic l_y, dynamic l_u, dynamic l_v) { dynamic l_iw = (this.cwid / this.n);
dynamic l_ih = (this.p.imgH(this.im) / this.n);
this.p.img(this.im, (this.cx + (hxMod(l_k, this.n) * l_iw)), (hxInt((l_k / this.n)) * l_ih), l_iw, l_ih, l_x, l_y, l_u, l_v); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-10794438), (-14739438));
dynamic l_tp = this.head(this.a.T('Moves: {0}', <dynamic>[this.moves]), l_w, null);
dynamic l_iw = this.p.imgW(this.im);
dynamic l_ih = this.p.imgH(this.im);
if ((l_iw == 0)) { return null; }
dynamic l_ah = (((l_h - l_tp) - this.a.bottom) - 64);
dynamic l_full = l_iw;
if ((l_w < l_ah)) { (l_iw = kg_U.min(l_iw, (l_ih * 1.02))); }
(this.cx = ((l_full - l_iw) / 2));
(this.cwid = l_iw);
dynamic l_k = kg_U.min(((l_w - 16) / l_iw), (l_ah / l_ih));
(this.W = (l_iw * l_k));
(this.H = (l_ih * l_k));
(this.bx = ((l_w - this.W) / 2));
(this.by = (l_tp + ((l_ah - this.H) / 2)));
dynamic l_u = (this.W / this.n);
dynamic l_v = (this.H / this.n);
this.a.box((this.bx - 6), (this.by - 6), (this.W + 12), (this.H + 12), 8, (-3562138));
this.a.box((this.bx - 2), (this.by - 2), (this.W + 4), (this.H + 4), 2, (-14739438));
if (((this.ended == true) || (this.peek > 0))) { this.p.img(this.im, this.cx, 0, l_iw, l_ih, this.bx, this.by, this.W, this.H); } else { { { dynamic l_g = 0;
dynamic l_g__1 = (this.n * this.n);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if (((l_i == this.grab) && (kg_U.hyp((this.gx - this.ox), (this.gy - this.oy)) > 8))) { continue; }
dynamic l_x = (this.bx + (hxMod(l_i, this.n) * l_u));
dynamic l_y = (this.by + (hxInt((l_i / this.n)) * l_v));
dynamic l_s = null;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.sl;
while ((l_g__2 < l_g__3.length)) { dynamic l_z = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxInt(hxGet(l_z, 0)) == l_i)) { (l_s = l_z); } } }
if ((l_s != null)) { { dynamic l_e = (1 - HxMath.pow((1 - hxGet(l_s, 2)), 3));
dynamic l_f = hxInt(hxGet(l_s, 1));
(l_x = ((this.bx + (hxMod(l_f, this.n) * l_u)) + (((l_x - this.bx) - (hxMod(l_f, this.n) * l_u)) * l_e)));
(l_y = ((this.by + (hxInt((l_f / this.n)) * l_v)) + (((l_y - this.by) - (hxInt((l_f / this.n)) * l_v)) * l_e))); } }
this.piece(hxGet(this.o, l_i), (l_x + 0.7), (l_y + 0.7), (l_u - 1.4), (l_v - 1.4));
if ((l_i == this.sel)) { this.a.edge((l_x + 1.5), (l_y + 1.5), (l_u - 3), (l_v - 3), 2, (-868018), 4); } else { if (((hxGet(this.o, l_i) == l_i) && (this.a.level == 'easy'))) { this.a.edge((l_x + 1), (l_y + 1), (l_u - 2), (l_v - 2), 2, (-1435771015), 2); } } } }
if (((this.grab >= 0) && (kg_U.hyp((this.gx - this.ox), (this.gy - this.oy)) > 8))) { { this.a.box(((this.gx - (l_u / 2)) + 5), ((this.gy - (l_v / 2)) + 8), l_u, l_v, 4, 1711276032);
this.piece(hxGet(this.o, this.grab), (this.gx - (l_u / 2)), (this.gy - (l_v / 2)), l_u, l_v);
this.a.edge((this.gx - (l_u / 2)), (this.gy - (l_v / 2)), l_u, l_v, 2, (-1), 2); } } } }
if (!(this.ended == true)) { this.a.btn(hxAdd('👀 ', this.a.T('Peek at the picture', null)), ((l_w / 2) - 120), ((l_h - this.a.bottom) - 54), 240, 44, () { (l_gthis.peek = 2); }, false, null); } }
  dynamic at(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / (this.W / this.n)));
dynamic l_r = HxMath.floor(((l_y - this.by) / (this.H / this.n)));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= this.n)) || (l_r >= this.n))) { return (-1); } else { return ((l_r * this.n) + l_c); } }
  dynamic swap(dynamic l_i, dynamic l_j) { dynamic l_t = hxGet(this.o, l_i);
(hxSet(this.o, l_i, hxGet(this.o, l_j)));
(hxSet(this.o, l_j, l_t));
(this.sl = <dynamic>[<dynamic>[(l_i * 1.0), l_j, 0], <dynamic>[(l_j * 1.0), l_i, 0]]);
hxPost(this.moves, this.moves = this.moves + 1);
(this.sel = (-1));
this.a.sound((((hxGet(this.o, l_i) == l_i) || (hxGet(this.o, l_j) == l_j)) ? 'match' : 'card'), null);
{ dynamic l_g = 0;
dynamic l_g__1 = this.o.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(this.o, l_k) != l_k)) { return null; } } }
dynamic l_mv = this.moves;
this.finish(null, hxAdd(hxAdd(this.a.T('You solved the puzzle!', null), ' '), this.a.T('Moves: {0}', <dynamic>[l_mv])), this.bestLine(l_mv, true, (dynamic l_x) { return hxAdd('', hxInt(l_x)); })); }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
(this.grab = this.at(l_x, l_y));
(this.gx = (this.ox = l_x));
(this.gy = (this.oy = l_y)); }
  dynamic move(dynamic l_x, dynamic l_y) { (this.gx = l_x);
(this.gy = l_y); }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.grab < 0)) { return null; }
dynamic l_f = this.grab;
dynamic l_t = this.at(l_x, l_y);
(this.grab = (-1));
if ((kg_U.hyp((l_x - this.ox), (l_y - this.oy)) > 8)) { { if (((l_t >= 0) && (l_t != l_f))) { { this.swap(l_f, l_t);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.sl;
while ((l_g__1 < l_g__2.length)) { dynamic l_s = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxInt(hxGet(l_s, 0)) != l_t)) { HxArr.push(l_g, l_s); } } }
(this.sl = l_g); } }
return null; } }
if ((this.sel < 0)) { { (this.sel = l_f);
this.a.sound('tap', 0.5); } } else { if ((this.sel == l_f)) { (this.sel = (-1)); } else { this.swap(this.sel, l_f); } } }
  void nw_kg_Pic(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Diff extends kg_Puzzle {
  static dynamic VW = 100.0;
  static dynamic VH = 74.0;
  static dynamic SCENE = <dynamic>[<String, dynamic>{'c': <dynamic>[(-8468238), (-1509633), (-7551125), (-10576310)], 'air': <dynamic>['☁️', '☁️', '🕊️', '🌈', '☀️', '🦅', '🐦'], 'land': <dynamic>['🐑', '🐑', '🌳', '🌳', '🌴', '🌻', '🌷', '🌼', '🐇', '🐐', '🪨', '🌾', '🏕️', '🦌', '🦋', '🍄']}, <String, dynamic>{'c': <dynamic>[(-14996898), (-10858852), (-12690822), (-14535602)], 'air': <dynamic>['⭐', '⭐', '⭐', '🌙', '✨', '☁️', '🌟'], 'land': <dynamic>['🐑', '🐪', '🐪', '🌴', '🌴', '⛺', '🔥', '🏠', '🐂', '🐐', '🪔', '🏺', '🪨', '🌵', '🐕', '🧺']}, <String, dynamic>{'c': <dynamic>[(-13942), (-5687), (-11557945), (-14718316)], 'air': <dynamic>['☀️', '☁️', '🕊️', '🐦', '☁️', '🌤️'], 'land': <dynamic>['⛵', '⛵', '🐟', '🐟', '🐠', '🐬', '🐋', '🐚', '⚓', '🦀', '🪸', '🐢', '🦑', '🛶', '🐙', '🏝️']}, <String, dynamic>{'c': <dynamic>[(-601461), (-3111), (-2510742), (-4881078)], 'air': <dynamic>['☀️', '☁️', '🦅', '🐦', '☁️', '🕊️'], 'land': <dynamic>['🐪', '🐫', '🌴', '🌵', '⛺', '🏺', '🪨', '🧺', '🍇', '🍞', '🐍', '🦎', '🏛️', '🌿', '🐐', '🪙']}];
  dynamic A = <dynamic>[];
  dynamic B = <dynamic>[];
  dynamic ds = <dynamic>[];
  dynamic sky = 0;
  dynamic miss = 0;
  dynamic hints = 3;
  dynamic X = <dynamic>[];
  dynamic S = 0.0;
  dynamic bad = null;
  dynamic glow = 0.0;
  dynamic gi = (-1);
  dynamic make() { (this.sky = kg_U.ri(0, 3));
dynamic l_sc = hxGet(kg_Diff.SCENE, this.sky);
dynamic l_n = ((this.a.level == 'easy') ? 12 : ((this.a.level == 'medium') ? 18 : 25));
dynamic l_k = ((this.a.level == 'easy') ? 5 : ((this.a.level == 'medium') ? 7 : 9));
(this.hints = ((this.a.level == 'easy') ? 3 : ((this.a.level == 'medium') ? 2 : 1)));
dynamic l_us = <dynamic>[];
dynamic l_spot; l_spot = (dynamic l_air, dynamic l_s) { { dynamic l_g = 0;
while ((l_g < 400)) { dynamic l_t = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = kg_U.between(8, 92.0);
dynamic l_y = ((l_air == true) ? kg_U.between(6, 22) : kg_U.between(34, 67.0));
dynamic l_ok = true;
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_us.length)) { dynamic l_u = hxGet(l_us, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((kg_U.hyp((hxGet(l_u, 0) - l_x), (hxGet(l_u, 1) - l_y)) < ((hxGet(l_u, 2) + l_s) * 0.5))) { (l_ok = false); } } }
if ((l_ok == true)) { { HxArr.push(l_us, <dynamic>[l_x, l_y, l_s]);
return <dynamic>[l_x, l_y]; } } } }
return null; };
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_n;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_air__1 = (hxMod(l_i, 4) == 0);
dynamic l_s__1 = ((l_air__1 == true) ? kg_U.between(8, 13) : (kg_U.between(8, 15) * ((this.a.level == 'hard') ? 0.82 : 1)));
dynamic l_q = l_spot(l_air__1, l_s__1);
if ((l_q == null)) { continue; }
if (!(l_air__1 == true)) { (l_s__1 = (l_s__1 * (0.75 + ((hxGet(l_q, 1) / 74.0) * 0.4)))); }
HxArr.push(this.A, <String, dynamic>{'e': kg_U.pick(((l_air__1 == true) ? hxField(l_sc, 'air') : hxField(l_sc, 'land'))), 'x': hxGet(l_q, 0), 'y': hxGet(l_q, 1), 's': l_s__1, 'r': 0, 'flip': (kg_U.rnd() < 0.5), 'hue': 0}); } }
HxArr.sort(this.A, (dynamic l_p, dynamic l_q__1) { if ((hxField(l_p, 'y') < hxField(l_q__1, 'y'))) { return (-1); } else { return 1; } });
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.A;
while ((l_g__5 < l_g__6.length)) { dynamic l_x__1 = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
HxArr.push(l_g__4, <String, dynamic>{'e': hxField(l_x__1, 'e'), 'x': hxField(l_x__1, 'x'), 'y': hxField(l_x__1, 'y'), 's': hxField(l_x__1, 's'), 'r': hxField(l_x__1, 'r'), 'flip': hxField(l_x__1, 'flip'), 'hue': 0}); } }
(this.B = l_g__4);
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
dynamic l_g__9 = this.A.length;
while ((l_g__8 < l_g__9)) { dynamic l_i__1 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
HxArr.push(l_g__7, l_i__1); } }
dynamic l_ix = kg_U.shuffle(l_g__7);
dynamic l_c = 0;
dynamic l_gone = <dynamic>[];
{ dynamic l_g__10 = 0;
while ((l_g__10 < l_ix.length)) { dynamic l_i__2 = hxGet(l_ix, l_g__10);
(l_g__10 = l_g__10 + 1);
if ((l_c >= l_k)) { break; }
dynamic l_x__2 = hxGet(this.B, l_i__2);
dynamic l_air__2 = (hxField(l_x__2, 'y') < 26);
dynamic l_w = kg_U.ri(0, 4);
dynamic l_was = hxGet(this.A, l_i__2);
{ final s_0 = l_w; if (s_0 == 0) { HxArr.push(l_gone, l_x__2); } else if (s_0 == 1) { { dynamic l_z = kg_U.pick(((l_air__2 == true) ? hxField(l_sc, 'air') : hxField(l_sc, 'land')));
if ((l_z == hxField(l_x__2, 'e'))) { continue; }
(hxPut(l_x__2, 'e', l_z)); } } else if (s_0 == 2) { { if ((HxStr.indexOf('☁️⭐🌙☀️🌈🌴🌳✨🌟🌤️🏠⛺🪨🏝️🏛️🌻🌷🌼🌾🍄🌵🏺🪙⚓🐚', hxField(l_x__2, 'e'), null) >= 0)) { continue; }
(hxPut(l_x__2, 'flip', !(hxField(l_x__2, 'flip') == true))); } } else if (s_0 == 3) { (hxPut(l_x__2, 's', (hxField(l_x__2, 's') * ((kg_U.rnd() < 0.5) ? 1.45 : 0.62)))); } else { (hxPut(l_x__2, 'r', ((kg_U.rnd() < 0.5) ? 0.6 : -.6))); } }
HxArr.push(this.ds, <String, dynamic>{'x': hxField(l_was, 'x'), 'y': hxField(l_was, 'y'), 'r': kg_U.max(7, (hxField(l_was, 's') * 0.75)), 'got': false, 'at': 0});
(l_c = l_c + 1); } }
{ dynamic l_g__11 = 0;
while ((l_g__11 < l_gone.length)) { dynamic l_g__12 = hxGet(l_gone, l_g__11);
(l_g__11 = l_g__11 + 1);
if ((kg_U.rnd() < 0.5)) { HxArr.remove(this.B, l_g__12); } else { { dynamic l_i__3 = HxArr.indexOf(this.B, l_g__12, null);
HxArr.remove(this.B, l_g__12);
HxArr.insert(this.A, 0, hxGet(this.A, 0));
HxArr.shift(this.A); } } } }
return 1; }
  dynamic help() { return this.a.T('Find what has changed between two pictures', null); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
{ dynamic l_g = 0;
dynamic l_g__1 = this.ds;
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((hxField(l_d, 'got') == true) && (hxField(l_d, 'at') < 1))) { { (hxPut(l_d, 'at', (hxField(l_d, 'at') + (l_dt * 3))));
(l_m = true); } } } }
if ((this.bad != null)) { { (hxSet(this.bad, 2, (hxGet(this.bad, 2) - l_dt)));
(l_m = true);
if ((hxGet(this.bad, 2) <= 0)) { (this.bad = null); } } }
if ((this.glow > 0)) { { (this.glow = (this.glow - l_dt));
(l_m = true); } }
if (!(super.step(l_dt) == true)) { return l_m; } else { return true; } }
  dynamic scene(dynamic l_l, dynamic l_x, dynamic l_y, dynamic l_k) { dynamic l_c = hxField(hxGet(kg_Diff.SCENE, this.sky), 'c');
dynamic l_W = (100.0 * l_k);
dynamic l_H = (74.0 * l_k);
this.p.save();
this.p.begin();
this.p.round(l_x, l_y, l_W, l_H, 12);
this.p.clip(false);
this.a.shade(l_x, l_y, l_W, (l_H * 0.45), 0, hxGet(l_c, 0), hxGet(l_c, 1));
this.a.shade(l_x, (l_y + (l_H * 0.4)), l_W, (l_H * 0.6), 0, hxGet(l_c, 2), hxGet(l_c, 3));
this.p.begin();
this.p.to(l_x, (l_y + (l_H * 0.42)));
this.p.quad((l_x + (l_W * 0.2)), (l_y + (l_H * 0.3)), (l_x + (l_W * 0.45)), (l_y + (l_H * 0.41)));
this.p.quad((l_x + (l_W * 0.72)), (l_y + (l_H * 0.26)), (l_x + l_W), (l_y + (l_H * 0.4)));
this.p.line((l_x + l_W), (l_y + (l_H * 0.5)));
this.p.line(l_x, (l_y + (l_H * 0.5)));
this.p.close();
this.p.fill(hxGet(l_c, 2), false);
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_t = hxGet(l_l, l_g);
(l_g = l_g + 1);
this.p.save();
this.p.move((l_x + (hxField(l_t, 'x') * l_k)), (l_y + (hxField(l_t, 'y') * l_k)));
if (((hxField(l_t, 'y') > 26) && (this.sky != 2))) { this.a.oval(0, ((hxField(l_t, 's') * l_k) * 0.46), ((hxField(l_t, 's') * l_k) * 0.42), ((hxField(l_t, 's') * l_k) * 0.1), 855638016); }
this.p.turn(hxField(l_t, 'r'));
if ((hxField(l_t, 'flip') == true)) { this.p.scale((-1), 1); }
this.a.txt(hxField(l_t, 'e'), 0, 0, (hxField(l_t, 's') * l_k), (-14016707), null, null, null);
this.p.restore(); } }
this.p.restore();
this.a.edge(l_x, l_y, l_W, l_H, 12, (-1817), 3); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-11833716), (-15062472));
dynamic l_n = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = this.ds;
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxField(l_d, 'got') == true)) { (l_n = l_n + 1); } } }
dynamic l_tp = this.head(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('🔎 ', l_n), ' / '), this.ds.length), '   ❌ '), this.miss), l_w, null);
dynamic l_ah = (((l_h - l_tp) - this.a.bottom) - 60);
dynamic l_wide = (l_w > l_h);
(this.S = ((l_wide == true) ? kg_U.min((((l_w - 30) / 2) / 100.0), (l_ah / 74.0)) : kg_U.min(((l_w - 16) / 100.0), (((l_ah - 10) / 2) / 74.0))));
(this.X = ((l_wide == true) ? <dynamic>[<dynamic>[(((l_w / 2) - (100.0 * this.S)) - 5), (l_tp + ((l_ah - (74.0 * this.S)) / 2))], <dynamic>[((l_w / 2) + 5), (l_tp + ((l_ah - (74.0 * this.S)) / 2))]] : <dynamic>[<dynamic>[((l_w - (100.0 * this.S)) / 2), ((l_tp + ((l_ah - 10) / 2)) - (74.0 * this.S))], <dynamic>[((l_w - (100.0 * this.S)) / 2), (l_tp + ((l_ah + 10) / 2))]]));
this.scene(this.A, hxGet(hxGet(this.X, 0), 0), hxGet(hxGet(this.X, 0), 1), this.S);
this.scene(this.B, hxGet(hxGet(this.X, 1), 0), hxGet(hxGet(this.X, 1), 1), this.S);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.X;
while ((l_g__2 < l_g__3.length)) { dynamic l_q = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.ds.length;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_d__1 = hxGet(this.ds, l_i);
if ((hxField(l_d__1, 'got') == true)) { this.a.ring((hxGet(l_q, 0) + (hxField(l_d__1, 'x') * this.S)), (hxGet(l_q, 1) + (hxField(l_d__1, 'y') * this.S)), ((hxField(l_d__1, 'r') * this.S) * (1.6 - (0.6 * kg_U.min(1, hxField(l_d__1, 'at'))))), (-11713), 4); } else { if (((this.glow > 0) && (this.gi == l_i))) { this.a.ring((hxGet(l_q, 0) + (hxField(l_d__1, 'x') * this.S)), (hxGet(l_q, 1) + (hxField(l_d__1, 'y') * this.S)), ((hxField(l_d__1, 'r') * this.S) * (1.2 + (HxMath.sin((this.glow * 8)) * 0.15))), (-42436), 4); } } } }
if ((this.bad != null)) { this.a.txt('✗', (hxGet(l_q, 0) + (hxGet(this.bad, 0) * this.S)), (hxGet(l_q, 1) + (hxGet(this.bad, 1) * this.S)), 30, (-4179669), true, null, null); } } }
if (!(this.ended == true)) { this.a.btn(hxAdd(hxAdd(hxAdd(hxAdd('💡 ', this.a.T('Hint', null)), ' ('), this.hints), ')'), ((l_w / 2) - 90), ((l_h - this.a.bottom) - 52), 180, 44, () { if (((l_gthis.hints <= 0) || (l_gthis.ended == true))) { return null; }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = l_gthis.ds.length;
while ((l_g__6 < l_g__7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
if (!(hxField(hxGet(l_gthis.ds, l_i__1), 'got') == true)) { { (l_gthis.gi = l_i__1);
(l_gthis.glow = 2.5);
hxPost(l_gthis.hints, l_gthis.hints = l_gthis.hints - 1);
l_gthis.a.sound('good', 0.5);
return null; } } } } }, false, (this.hints > 0)); } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.X;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_u = ((l_x - hxGet(l_q, 0)) / this.S);
dynamic l_v = ((l_y - hxGet(l_q, 1)) / this.S);
if (((((l_u < 0) || (l_v < 0)) || (l_u > 100.0)) || (l_v > 74.0))) { continue; }
dynamic l_b = null;
dynamic l_bd = 1e9;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.ds;
while ((l_g__2 < l_g__3.length)) { dynamic l_d = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_z = kg_U.hyp((hxField(l_d, 'x') - l_u), (hxField(l_d, 'y') - l_v));
if (((l_z < (hxField(l_d, 'r') + 2)) && (l_z < l_bd))) { { (l_bd = l_z);
(l_b = l_d); } } } }
if ((l_b != null)) { { if ((hxField(l_b, 'got') == true)) { return null; }
(hxPut(l_b, 'got', true));
this.a.sound('good', null);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.ds;
while ((l_g__4 < l_g__5.length)) { dynamic l_d__1 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if (!(hxField(l_d__1, 'got') == true)) { return null; } } }
dynamic l_t = (hxInt(this.clockT) + (this.miss * 5));
this.finish(null, hxAdd(hxAdd(this.a.T('You solved the puzzle!', null), ' '), kg_U.clock(this.clockT)), this.bestLine(l_t, true, (dynamic l_x__1) { return kg_U.clock(l_x__1); })); } } else { { hxPost(this.miss, this.miss = this.miss + 1);
(this.bad = <dynamic>[l_u, l_v, 0.7]);
this.a.sound('miss', 0.7); } }
return null; } } }
  void nw_kg_Diff(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_ChessR extends kg_Rules {
  static dynamic V = <dynamic>[0, 100, 320, 330, 500, 900, 0];
  static dynamic P = <dynamic>[<dynamic>[], <dynamic>[0, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 50, 10, 10, 20, 30, 30, 20, 10, 10, 5, 5, 10, 25, 25, 10, 5, 5, 0, 0, 0, 20, 20, 0, 0, 0, 5, (-5), (-10), 0, 0, (-10), (-5), 5, 5, 10, 10, (-20), (-20), 10, 10, 5, 0, 0, 0, 0, 0, 0, 0, 0], <dynamic>[(-50), (-40), (-30), (-30), (-30), (-30), (-40), (-50), (-40), (-20), 0, 0, 0, 0, (-20), (-40), (-30), 0, 10, 15, 15, 10, 0, (-30), (-30), 5, 15, 20, 20, 15, 5, (-30), (-30), 0, 15, 20, 20, 15, 0, (-30), (-30), 5, 10, 15, 15, 10, 5, (-30), (-40), (-20), 0, 5, 5, 0, (-20), (-40), (-50), (-40), (-30), (-30), (-30), (-30), (-40), (-50)], <dynamic>[(-20), (-10), (-10), (-10), (-10), (-10), (-10), (-20), (-10), 0, 0, 0, 0, 0, 0, (-10), (-10), 0, 5, 10, 10, 5, 0, (-10), (-10), 5, 5, 10, 10, 5, 5, (-10), (-10), 0, 10, 10, 10, 10, 0, (-10), (-10), 10, 10, 10, 10, 10, 10, (-10), (-10), 5, 0, 0, 0, 0, 5, (-10), (-20), (-10), (-10), (-10), (-10), (-10), (-10), (-20)], <dynamic>[0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 10, 10, 10, 10, 10, 5, (-5), 0, 0, 0, 0, 0, 0, (-5), (-5), 0, 0, 0, 0, 0, 0, (-5), (-5), 0, 0, 0, 0, 0, 0, (-5), (-5), 0, 0, 0, 0, 0, 0, (-5), (-5), 0, 0, 0, 0, 0, 0, (-5), 0, 0, 0, 5, 5, 0, 0, 0], <dynamic>[(-20), (-10), (-10), (-5), (-5), (-10), (-10), (-20), (-10), 0, 0, 0, 0, 0, 0, (-10), (-10), 0, 5, 5, 5, 5, 0, (-10), (-5), 0, 5, 5, 5, 5, 0, (-5), 0, 0, 5, 5, 5, 5, 0, (-5), (-10), 5, 5, 5, 5, 5, 0, (-10), (-10), 0, 5, 0, 0, 0, 0, (-10), (-20), (-10), (-10), (-5), (-5), (-10), (-10), (-20)], <dynamic>[(-30), (-40), (-40), (-50), (-50), (-40), (-40), (-30), (-30), (-40), (-40), (-50), (-50), (-40), (-40), (-30), (-30), (-40), (-40), (-50), (-50), (-40), (-40), (-30), (-30), (-40), (-40), (-50), (-50), (-40), (-40), (-30), (-20), (-30), (-30), (-40), (-40), (-30), (-30), (-20), (-10), (-20), (-20), (-20), (-20), (-20), (-20), (-10), 20, 20, 0, 0, 0, 0, 20, 20, 20, 30, 10, 0, 0, 10, 30, 20]];
  static dynamic W = (() { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 13)) { dynamic l_k = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < 64)) { dynamic l_i = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, ((l_k == 0) ? 0 : ((l_k < 7) ? (hxGet(kg_ChessR.V, l_k) + hxGet(hxGet(kg_ChessR.P, l_k), l_i)) : (-(hxGet(kg_ChessR.V, (l_k - 6)) + hxGet(hxGet(kg_ChessR.P, (l_k - 6)), (l_i ^ 56))))))); } }
HxArr.push(l_g, l_g__2); } }
return l_g; } })();
  static dynamic steps(dynamic l_l) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 64)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_d = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_r = ((l_i >> 3) + hxGet(l_d, 0));
dynamic l_c = ((l_i & 7) + hxGet(l_d, 1));
if (((((l_r >= 0) && (l_r < 8)) && (l_c >= 0)) && (l_c < 8))) { HxArr.push(l_g__2, ((l_r * 8) + l_c)); } } }
HxArr.push(l_g, l_g__2); } }
return l_g; }
  static dynamic KN = kg_ChessR.steps(<dynamic>[<dynamic>[(-2), (-1)], <dynamic>[(-2), 1], <dynamic>[(-1), (-2)], <dynamic>[(-1), 2], <dynamic>[1, (-2)], <dynamic>[1, 2], <dynamic>[2, (-1)], <dynamic>[2, 1]]);
  static dynamic KG = kg_ChessR.steps(<dynamic>[<dynamic>[(-1), (-1)], <dynamic>[(-1), 0], <dynamic>[(-1), 1], <dynamic>[0, (-1)], <dynamic>[0, 1], <dynamic>[1, (-1)], <dynamic>[1, 0], <dynamic>[1, 1]]);
  static dynamic RAY = (() { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 64)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = <dynamic>[<dynamic>[(-1), 0], <dynamic>[1, 0], <dynamic>[0, (-1)], <dynamic>[0, 1], <dynamic>[(-1), (-1)], <dynamic>[(-1), 1], <dynamic>[1, (-1)], <dynamic>[1, 1]];
while ((l_g__3 < l_g__4.length)) { dynamic l_d = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_o = <dynamic>[];
dynamic l_r = ((l_i >> 3) + hxGet(l_d, 0));
dynamic l_c = ((l_i & 7) + hxGet(l_d, 1));
while (((((l_r >= 0) && (l_r < 8)) && (l_c >= 0)) && (l_c < 8))) { HxArr.push(l_o, ((l_r * 8) + l_c));
(l_r = (l_r + hxGet(l_d, 0)));
(l_c = (l_c + hxGet(l_d, 1))); }
HxArr.push(l_g__2, l_o); } }
HxArr.push(l_g, l_g__2); } }
return l_g; } })();
  static dynamic hit(dynamic l_b, dynamic l_i, dynamic l_by) { dynamic l_o = (l_by * 6);
{ dynamic l_g = 0;
dynamic l_g__1 = hxGet(kg_ChessR.KN, l_i);
while ((l_g < l_g__1.length)) { dynamic l_k = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxGet(l_b, l_k) == (l_o + 2))) { return true; } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxGet(kg_ChessR.KG, l_i);
while ((l_g__2 < l_g__3.length)) { dynamic l_k__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxGet(l_b, l_k__1) == (l_o + 6))) { return true; } } }
dynamic l_R = hxGet(kg_ChessR.RAY, l_i);
{ dynamic l_g__4 = 0;
while ((l_g__4 < 8)) { dynamic l_d = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_q = (l_o + ((l_d < 4) ? 4 : 3));
{ dynamic l_g__5 = 0;
dynamic l_g__6 = hxGet(l_R, l_d);
while ((l_g__5 < l_g__6.length)) { dynamic l_k__2 = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
dynamic l_x = hxGet(l_b, l_k__2);
if ((l_x != 0)) { { if (((l_x == l_q) || (l_x == (l_o + 5)))) { return true; }
break; } } } } } }
dynamic l_c = (l_i & 7);
if ((l_by == 0)) { { if ((l_i < 56)) { { if (((l_c > 0) && (hxGet(l_b, (l_i + 7)) == 1))) { return true; }
if (((l_c < 7) && (hxGet(l_b, (l_i + 9)) == 1))) { return true; } } } } } else { if ((l_i > 7)) { { if (((l_c > 0) && (hxGet(l_b, (l_i - 9)) == 7))) { return true; }
if (((l_c < 7) && (hxGet(l_b, (l_i - 7)) == 7))) { return true; } } } }
return false; }
  static dynamic check(dynamic l_s, dynamic l_side) { dynamic l_k = HxArr.indexOf(hxField(l_s, 'b'), ((l_side * 6) + 6), null);
if ((l_k >= 0)) { return kg_ChessR.hit(hxField(l_s, 'b'), l_k, (1 - l_side)); } else { return false; } }
  static dynamic worth(dynamic l_m) { return (((hxField(l_m, 'c') != 0) ? ((hxGet(kg_ChessR.V, (hxMod((hxField(l_m, 'c') - 1), 6) + 1)) * 10) + 100) : 0) + (hxField(l_m, 'pr') * 200)); }
  static dynamic keyOf(dynamic l_s) { return hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(HxArr.join(hxField(l_s, 'b'), ','), hxField(l_s, 't')), '.'), hxField(l_s, 'cas')), '.'), hxField(l_s, 'ep')); }
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0); }
return <String, dynamic>{'b': HxArr.concat(HxArr.concat(<dynamic>[10, 8, 9, 11, 12, 9, 8, 10, 7, 7, 7, 7, 7, 7, 7, 7], l_g), <dynamic>[1, 1, 1, 1, 1, 1, 1, 1, 4, 2, 3, 5, 6, 3, 2, 4]), 't': 0, 'cas': 15, 'ep': (-1), 'half': 0, 'v': 0}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic all(dynamic l_s, dynamic l_takes) { dynamic l_b = hxField(l_s, 'b');
dynamic l_t = hxField(l_s, 't');
dynamic l_lo = (l_t * 6);
dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 64)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = hxGet(l_b, l_i);
if (!((l_x > l_lo) && (l_x <= (l_lo + 6)))) { continue; }
dynamic l_k = (l_x - l_lo);
if ((l_k == 1)) { { dynamic l_d = ((l_t == 0) ? (-8) : 8);
dynamic l_r = (l_i >> 3);
dynamic l_c = (l_i & 7);
dynamic l_last = ((l_t == 0) ? (l_r == 1) : (l_r == 6));
dynamic l_to = (l_i + l_d);
dynamic l_add; l_add = (dynamic l_to__1, dynamic l_cp, dynamic l_kk) { if ((l_last == true)) { { { dynamic l_q = 5;
HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to__1, 'pr': l_q, 'c': l_cp, 'k': 0}); }
{ dynamic l_q__1 = 2;
HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to__1, 'pr': l_q__1, 'c': l_cp, 'k': 0}); }
{ dynamic l_q__2 = 4;
HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to__1, 'pr': l_q__2, 'c': l_cp, 'k': 0}); }
{ dynamic l_q__3 = 3;
HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to__1, 'pr': l_q__3, 'c': l_cp, 'k': 0}); } } } else { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to__1, 'pr': 0, 'c': l_cp, 'k': l_kk}); } };
if (((hxGet(l_b, l_to) == 0) && (!(l_takes == true) || (l_last == true)))) { { l_add(l_to, 0, 0);
if (((!(l_takes == true) && (l_r == ((l_t == 0) ? 6 : 1))) && (hxGet(l_b, (l_to + l_d)) == 0))) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': (l_to + l_d), 'pr': 0, 'c': 0, 'k': 3}); } } }
{ { dynamic l_e = (-1);
if ((((l_c + l_e) >= 0) && ((l_c + l_e) < 8))) { { dynamic l_q__4 = hxGet(l_b, (l_to + l_e));
if (((l_q__4 != 0) && !((l_q__4 > l_lo) && (l_q__4 <= (l_lo + 6))))) { l_add((l_to + l_e), l_q__4, 0); } else { if ((((l_to + l_e) == hxField(l_s, 'ep')) && (hxField(l_s, 'ep') >= 0))) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': (l_to + l_e), 'pr': 0, 'c': (7 - l_lo), 'k': 2}); } } } } }
{ dynamic l_e__1 = 1;
if ((((l_c + l_e__1) >= 0) && ((l_c + l_e__1) < 8))) { { dynamic l_q__5 = hxGet(l_b, (l_to + l_e__1));
if (((l_q__5 != 0) && !((l_q__5 > l_lo) && (l_q__5 <= (l_lo + 6))))) { l_add((l_to + l_e__1), l_q__5, 0); } else { if ((((l_to + l_e__1) == hxField(l_s, 'ep')) && (hxField(l_s, 'ep') >= 0))) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': (l_to + l_e__1), 'pr': 0, 'c': (7 - l_lo), 'k': 2}); } } } } } } } } else { if (((l_k == 2) || (l_k == 6))) { { { dynamic l_g__1 = 0;
dynamic l_g__2 = ((l_k == 2) ? hxGet(kg_ChessR.KN, l_i) : hxGet(kg_ChessR.KG, l_i));
while ((l_g__1 < l_g__2.length)) { dynamic l_j = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_q__6 = hxGet(l_b, l_j);
if ((((l_q__6 == 0) ? !(l_takes == true) : !((l_q__6 > l_lo) && (l_q__6 <= (l_lo + 6)))) == true)) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_j, 'pr': 0, 'c': l_q__6, 'k': 0}); } } }
if (((l_k == 6) && !(l_takes == true))) { { dynamic l_h = ((l_t == 0) ? 60 : 4);
if (((l_i == l_h) && !(kg_ChessR.hit(l_b, l_h, (1 - l_t)) == true))) { { if ((((((hxField(l_s, 'cas') & ((l_t == 0) ? 1 : 4)) != 0) && (hxGet(l_b, (l_h + 1)) == 0)) && (hxGet(l_b, (l_h + 2)) == 0)) && !(kg_ChessR.hit(l_b, (l_h + 1), (1 - l_t)) == true))) { HxArr.push(l_o, <String, dynamic>{'f': l_h, 't': (l_h + 2), 'pr': 0, 'c': 0, 'k': 1}); }
if (((((((hxField(l_s, 'cas') & ((l_t == 0) ? 2 : 8)) != 0) && (hxGet(l_b, (l_h - 1)) == 0)) && (hxGet(l_b, (l_h - 2)) == 0)) && (hxGet(l_b, (l_h - 3)) == 0)) && !(kg_ChessR.hit(l_b, (l_h - 1), (1 - l_t)) == true))) { HxArr.push(l_o, <String, dynamic>{'f': l_h, 't': (l_h - 2), 'pr': 0, 'c': 0, 'k': 1}); } } } } } } } else { { dynamic l_R = hxGet(kg_ChessR.RAY, l_i);
{ dynamic l_g__3 = ((l_k == 3) ? 4 : 0);
dynamic l_g__4 = ((l_k == 4) ? 4 : 8);
while ((l_g__3 < l_g__4)) { dynamic l_d__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
{ dynamic l_g__5 = 0;
dynamic l_g__6 = hxGet(l_R, l_d__1);
while ((l_g__5 < l_g__6.length)) { dynamic l_j__1 = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
dynamic l_q__7 = hxGet(l_b, l_j__1);
if ((l_q__7 == 0)) { { if (!(l_takes == true)) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_j__1, 'pr': 0, 'c': 0, 'k': 0}); } } } else { { if (!((l_q__7 > l_lo) && (l_q__7 <= (l_lo + 6)))) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_j__1, 'pr': 0, 'c': l_q__7, 'k': 0}); }
break; } } } } } } } } } } }
return l_o; }
  dynamic apply(dynamic l_s, dynamic l_m) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
dynamic l_x = hxGet(l_b, hxField(l_m, 'f'));
dynamic l_v = (hxField(l_s, 'v') - hxGet(hxGet(kg_ChessR.W, l_x), hxField(l_m, 'f')));
dynamic l_cas = hxField(l_s, 'cas');
(hxSet(l_b, hxField(l_m, 'f'), 0));
if ((hxField(l_m, 'k') == 2)) { { dynamic l_q = (hxField(l_m, 't') + ((hxField(l_s, 't') == 0) ? 8 : (-8)));
(l_v = (l_v - hxGet(hxGet(kg_ChessR.W, hxGet(l_b, l_q)), l_q)));
(hxSet(l_b, l_q, 0)); } } else { if ((hxField(l_m, 'c') != 0)) { (l_v = (l_v - hxGet(hxGet(kg_ChessR.W, hxField(l_m, 'c')), hxField(l_m, 't')))); } }
if ((hxField(l_m, 'pr') != 0)) { (l_x = ((hxField(l_s, 't') * 6) + hxField(l_m, 'pr'))); }
(hxSet(l_b, hxField(l_m, 't'), l_x));
(l_v = (l_v + hxGet(hxGet(kg_ChessR.W, l_x), hxField(l_m, 't'))));
if ((hxField(l_m, 'k') == 1)) { { dynamic l_a = ((hxField(l_m, 't') > hxField(l_m, 'f')) ? (hxField(l_m, 'f') + 3) : (hxField(l_m, 'f') - 4));
dynamic l_z = ((hxField(l_m, 't') > hxField(l_m, 'f')) ? (hxField(l_m, 'f') + 1) : (hxField(l_m, 'f') - 1));
dynamic l_rk = hxGet(l_b, l_a);
(hxSet(l_b, l_a, 0));
(hxSet(l_b, l_z, l_rk));
(l_v = (l_v + (hxGet(hxGet(kg_ChessR.W, l_rk), l_z) - hxGet(hxGet(kg_ChessR.W, l_rk), l_a)))); } }
if ((l_cas != 0)) { { { dynamic l_q__1 = hxField(l_m, 'f');
if ((l_q__1 == 60)) { (l_cas = (l_cas & 12)); } else { if ((l_q__1 == 4)) { (l_cas = (l_cas & 3)); } else { if ((l_q__1 == 63)) { (l_cas = (l_cas & 14)); } else { if ((l_q__1 == 56)) { (l_cas = (l_cas & 13)); } else { if ((l_q__1 == 7)) { (l_cas = (l_cas & 11)); } else { if ((l_q__1 == 0)) { (l_cas = (l_cas & 7)); } } } } } } }
{ dynamic l_q__2 = hxField(l_m, 't');
if ((l_q__2 == 60)) { (l_cas = (l_cas & 12)); } else { if ((l_q__2 == 4)) { (l_cas = (l_cas & 3)); } else { if ((l_q__2 == 63)) { (l_cas = (l_cas & 14)); } else { if ((l_q__2 == 56)) { (l_cas = (l_cas & 13)); } else { if ((l_q__2 == 7)) { (l_cas = (l_cas & 11)); } else { if ((l_q__2 == 0)) { (l_cas = (l_cas & 7)); } } } } } } } } }
return <String, dynamic>{'b': l_b, 't': (1 - hxField(l_s, 't')), 'cas': l_cas, 'ep': ((hxField(l_m, 'k') == 3) ? ((hxField(l_m, 'f') + hxField(l_m, 't')) >> 1) : (-1)), 'half': ((((hxField(l_m, 'c') != 0) || (hxGet(hxField(l_s, 'b'), hxField(l_m, 'f')) == 1)) || (hxGet(hxField(l_s, 'b'), hxField(l_m, 'f')) == 7)) ? 0 : (hxField(l_s, 'half') + 1)), 'v': l_v}; }
  dynamic legal(dynamic l_s) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.all(l_s, false);
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if (!(kg_ChessR.check(this.apply(l_s, l_m), hxField(l_s, 't')) == true)) { HxArr.push(l_g, l_m); } } }
return l_g; }
  dynamic order(dynamic l_s, dynamic l_m) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_m.length)) { dynamic l_x = hxGet(l_m, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'m': l_x, 'v': (kg_ChessR.worth(l_x) - ((hxField(l_x, 'c') != 0) ? hxGet(kg_ChessR.V, (hxMod((hxGet(hxField(l_s, 'b'), hxField(l_x, 'f')) - 1), 6) + 1)) : 0))}); } }
dynamic l_o = l_g;
HxArr.sort(l_o, (dynamic l_a, dynamic l_b) { return (hxField(l_b, 'v') - hxField(l_a, 'v')); });
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_o.length)) { dynamic l_x__1 = hxGet(l_o, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, hxField(l_x__1, 'm')); } }
return l_g__2; }
  dynamic quiet(dynamic l_s, dynamic l_a, dynamic l_b, dynamic l_d) { if (((((this.nodes = this.nodes + 1) & 63) == 0) && (HxSys.time() > this.end))) { (this.out = true); }
if ((this.out == true)) { return 0; }
dynamic l_st = ((hxField(l_s, 't') == 0) ? hxField(l_s, 'v') : (-hxField(l_s, 'v')));
if ((l_st >= l_b)) { return l_b; }
if ((l_st > l_a)) { (l_a = l_st); }
if ((l_d <= 0)) { return l_a; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.order(l_s, this.all(l_s, true));
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxField(l_m, 'c') == ((hxField(l_s, 't') * (-6)) + 12))) { return 90000; }
dynamic l_v = (-this.quiet(this.apply(l_s, l_m), (-l_b), (-l_a), (l_d - 1)));
if ((this.out == true)) { return 0; }
if ((l_v >= l_b)) { return l_b; }
if ((l_v > l_a)) { (l_a = l_v); } } }
return l_a; }
  dynamic killer = HxIntMap();
  dynamic think(dynamic l_s, dynamic l_d, dynamic l_a, dynamic l_b, dynamic l_ply) { if ((l_d <= 0)) { return this.quiet(l_s, l_a, l_b, 5); }
if (((((this.nodes = this.nodes + 1) & 31) == 0) && (HxSys.time() > this.end))) { (this.out = true); }
if ((this.out == true)) { return 0; }
dynamic l_any = false;
dynamic l_l = this.order(l_s, this.all(l_s, false));
dynamic l_kl = ((this.killer.exists(l_ply) == true) ? this.killer.get(l_ply) : (-1));
if ((l_kl >= 0)) { { dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if (((((hxField(hxGet(l_l, l_i), 'f') * 64) + hxField(hxGet(l_l, l_i), 't')) == l_kl) && (hxField(hxGet(l_l, l_i), 'c') == 0))) { { dynamic l_x = hxGet(HxArr.splice(l_l, l_i, 1), 0);
dynamic l_j = 0;
while (((l_j < l_l.length) && (hxField(hxGet(l_l, l_j), 'c') != 0))) { (l_j = l_j + 1); }
HxArr.insert(l_l, l_j, l_x);
break; } } } } }
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_l.length)) { dynamic l_m = hxGet(l_l, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_n = this.apply(l_s, l_m);
if ((kg_ChessR.check(l_n, hxField(l_s, 't')) == true)) { continue; }
(l_any = true);
dynamic l_v = (-this.think(l_n, (l_d - 1), (-l_b), (-l_a), (l_ply + 1)));
if ((this.out == true)) { return 0; }
if ((l_v >= l_b)) { { if ((hxField(l_m, 'c') == 0)) { { dynamic l_v__1 = ((hxField(l_m, 'f') * 64) + hxField(l_m, 't'));
this.killer.set(l_ply, l_v__1); } }
return l_b; } }
if ((l_v > l_a)) { (l_a = l_v); } } }
if ((l_any == true)) { return l_a; } else { if ((kg_ChessR.check(l_s, hxField(l_s, 't')) == true)) { return ((-100000) + l_ply); } else { return 0; } } }
  dynamic ai(dynamic l_s, dynamic l_l) { dynamic l_ms = this.order(l_s, kg_U.shuffle(this.legal(l_s)));
if ((l_ms.length == 0)) { return null; }
(this.end = (HxSys.time() + ((l_l == 'hard') ? 3.2 : 1.5)));
(this.out = false);
(this.nodes = 0);
(this.killer = HxIntMap());
dynamic l_mx = ((l_l == 'easy') ? 1 : ((l_l == 'medium') ? 2 : 12));
dynamic l_nz = ((l_l == 'easy') ? 140 : ((l_l == 'medium') ? 30 : 0));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_ms.length)) { dynamic l_m = hxGet(l_ms, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'m': l_m, 'v': 0.0}); } }
dynamic l_sc = l_g;
{ dynamic l_g__2 = 1;
dynamic l_g__3 = (l_mx + 1);
while ((l_g__2 < l_g__3)) { dynamic l_d = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_a = -1e6;
dynamic l_c = <dynamic>[];
dynamic l_o = false;
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_sc.length)) { dynamic l_x = hxGet(l_sc, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_v; if ((l_nz > 0)) { { 
l_v = ((l_l == 'easy') ? (-this.quiet(this.apply(l_s, hxField(l_x, 'm')), -1e6, 1e6, 0)) : (-this.think(this.apply(l_s, hxField(l_x, 'm')), (l_d - 1), -1e6, 1e6, 1))); } } else { l_v = (-this.think(this.apply(l_s, hxField(l_x, 'm')), (l_d - 1), -1e6, (-l_a), 1)); }
if ((this.out == true)) { { (l_o = true);
break; } }
if ((l_v > l_a)) { (l_a = l_v); } else { if ((l_nz == 0)) { (l_v = (l_a - 1)); } }
HxArr.push(l_c, <String, dynamic>{'m': hxField(l_x, 'm'), 'v': l_v}); } }
if ((l_o == true)) { { if (((l_c.length > 0) && (l_nz == 0))) { { HxArr.sort(l_c, (dynamic l_p, dynamic l_q) { if ((hxField(l_p, 'v') < hxField(l_q, 'v'))) { return 1; } else { if ((hxField(l_p, 'v') > hxField(l_q, 'v'))) { return (-1); } else { return 0; } } });
if (((hxField(hxGet(l_c, 0), 'm') == hxField(hxGet(l_sc, 0), 'm')) || (l_c.length > 1))) { (l_sc = l_c); } } }
break; } }
(l_sc = l_c);
if ((l_nz > 0)) { { dynamic l_g__5 = 0;
while ((l_g__5 < l_sc.length)) { dynamic l_x__1 = hxGet(l_sc, l_g__5);
(l_g__5 = l_g__5 + 1);
(hxPut(l_x__1, 'v', (hxField(l_x__1, 'v') + ((kg_U.rnd() - 0.5) * l_nz)))); } } }
HxArr.sort(l_sc, (dynamic l_p__1, dynamic l_q__1) { if ((hxField(l_p__1, 'v') < hxField(l_q__1, 'v'))) { return 1; } else { if ((hxField(l_p__1, 'v') > hxField(l_q__1, 'v'))) { return (-1); } else { return 0; } } });
if ((l_a > 90000)) { break; } } }
if ((((l_l == 'easy') && (l_sc.length > 2)) && (kg_U.rnd() < 0.25))) { return hxField(hxGet(l_sc, (1 + hxInt((kg_U.rnd() * kg_U.min(3, (l_sc.length - 1)))))), 'm'); }
return hxField(hxGet(l_sc, 0), 'm'); }
  dynamic seen = HxStringMap();
  dynamic tr;
  dynamic result(dynamic l_s) { if ((this.legal(l_s).length == 0)) { { if ((kg_ChessR.check(l_s, hxField(l_s, 't')) == true)) { return <String, dynamic>{'w': (1 - hxField(l_s, 't')), 'text': null}; } else { return <String, dynamic>{'w': (-1), 'text': this.tr('Stalemate: no one can move, and no one is in check.')}; } } }
dynamic l_n = this.seen.get(kg_ChessR.keyOf(l_s));
if (((l_n != null) && (l_n >= 3))) { return <String, dynamic>{'w': (-1), 'text': this.tr('The same position came three times.')}; }
if ((hxField(l_s, 'half') >= 100)) { return <String, dynamic>{'w': (-1), 'text': this.tr('Fifty moves without a capture or a soldier moving.')}; }
dynamic l_mi = 0;
dynamic l_ot = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_s, 'b');
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_k = ((l_x == 0) ? 6 : (hxMod((l_x - 1), 6) + 1));
if ((l_k == 6)) { continue; }
if (((l_k == 2) || (l_k == 3))) { (l_mi = l_mi + 1); } else { (l_ot = l_ot + 1); } } }
if (((l_ot == 0) && (l_mi <= 1))) { return <String, dynamic>{'w': (-1), 'text': this.tr('There are not enough pieces left to win.')}; } else { return null; } }
  void nw_kg_ChessR() { nw_kg_Rules(); }
}
class kg_Chess extends kg_Duo {
  static dynamic NAME = <dynamic>['', 'A soldier of light', 'Saint George', 'A holy bishop', 'The Church', 'The Archangel Gabriel', 'The Archangel Michael', 'A little demon', 'The dragon', 'A false prophet', 'The tower of Babel', 'The old serpent', 'The devil'];
  static dynamic ROLE = <dynamic>['', 'Pawn', 'Knight', 'Bishop', 'Rook', 'Queen', 'King'];
  static dynamic HOW = <dynamic>['', 'Armed with the shield of faith. Moves forward one square (two on its first move) and captures diagonally. At the far end it becomes a stronger piece.', 'The brave soldier of Christ. Jumps in an L shape, even over other pieces.', 'A shepherd of the Church. Moves any number of squares diagonally.', 'A strong tower for God’s people. Moves any number of squares up, down or sideways.', 'The messenger of good news. Moves any number of squares in any direction.', 'He leads the armies of heaven. Moves one square in any direction.', 'A small temptation. Moves forward one square (two on its first move) and captures diagonally.', 'Fierce, but defeated. Jumps in an L shape, even over other pieces.', 'He tells lies about God. Moves any number of squares diagonally.', 'Built by pride, never finished. Moves any number of squares up, down or sideways.', 'The deceiver from the garden. Moves any number of squares in any direction.', 'The enemy of our souls. Moves one square in any direction.'];
  static dynamic VERSE = <dynamic>[<dynamic>[], <dynamic>['Ephesians', 6, 16, 16], <dynamic>['2 Timothy', 2, 3, 3], <dynamic>['1 Peter', 5, 2, 2], <dynamic>['Proverbs', 18, 10, 10], <dynamic>['Luke', 1, 19, 19], <dynamic>['Revelation', 12, 7, 7], <dynamic>['James', 4, 7, 7], <dynamic>['Revelation', 12, 9, 9], <dynamic>['Matthew', 7, 15, 15], <dynamic>['Genesis', 11, 4, 4], <dynamic>['Genesis', 3, 1, 1], <dynamic>['1 Peter', 5, 8, 8]];
  dynamic hist = <dynamic>[];
  dynamic was0 = <dynamic>[];
  dynamic sel = (-1);
  dynamic ms = <dynamic>[];
  dynamic gm;
  dynamic gt = 0.0;
  dynamic gp = 0;
  dynamic drag;
  dynamic cr;
  dynamic taken = <dynamic>[<dynamic>[], <dynamic>[]];
  dynamic undoT = 0.0;
  dynamic hintM;
  dynamic hinting;
  dynamic setup() { dynamic l_gthis = this;
super.setup();
(this.hist = <dynamic>[]);
(this.was0 = <dynamic>[]);
dynamic l_k = this.a.kept('chess_save');
if ((((l_k != null) && (hxField(l_k, 'hist') != null)) && (hxField(l_k, 'mode') != 'net'))) { { dynamic l_h = hxField(l_k, 'hist');
if ((l_h.length > 1)) { HxArr.insert(hxField(this.a.card, 'btns'), 1, <String, dynamic>{'t': hxAdd('↻ ', this.a.T('Continue the saved battle', null)), 'f': () { l_gthis.begin((((hxField(l_k, 'mode') == 'two') || (hxField(l_k, 'mode') == 'local')) ? 'local' : 'cpu'), null);
l_gthis.replay(l_h);
l_gthis.after2(); }, 'main': false}); } } } }
  dynamic after2() { dynamic l_e = this.r.result(this.s);
if ((l_e == null)) { this.next(); } }
  dynamic replay(dynamic l_h) { (this.s = this.r.init(1));
(this.hist = <dynamic>[]);
(this.was0 = <dynamic>[]);
(this.taken = <dynamic>[<dynamic>[], <dynamic>[]]);
(this.cr.seen = HxStringMap());
this.mark();
{ dynamic l_g = 0;
while ((l_g < l_h.length)) { dynamic l_x = hxGet(l_h, l_g);
(l_g = l_g + 1);
dynamic l_f = hxGet(l_x, 0);
dynamic l_t = hxGet(l_x, 1);
dynamic l_q = ((hxGet(l_x, 2) == null) ? '' : HxStr.toLowerCase(HxStd.string(hxGet(l_x, 2))));
dynamic l_pr = ((l_q == '') ? 0 : HxStr.indexOf(' pnbrqk', l_q, null));
dynamic l_got = null;
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.r.legal(this.s);
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((((hxField(l_m, 'f') == l_f) && (hxField(l_m, 't') == l_t)) && (hxField(l_m, 'pr') == l_pr))) { (l_got = l_m); } } }
if ((l_got == null)) { break; }
this.push(l_got);
(this.s = this.r.apply(this.s, l_got));
this.mark(); } }
(this.sel = (-1));
(this.ms = <dynamic>[]);
this.a.touch(); }
  dynamic push(dynamic l_m) { HxArr.push(this.was0, this.s);
HxArr.push(this.hist, l_m);
if ((hxField(l_m, 'c') != 0)) { HxArr.push(hxGet(this.taken, hxField(this.s, 't')), hxField(l_m, 'c')); } }
  dynamic mark() { dynamic l_k = kg_ChessR.keyOf(this.s);
{ dynamic l_this_ = this.cr.seen;
dynamic l_v = (((this.cr.seen.exists(l_k) == true) ? this.cr.seen.get(l_k) : 0) + 1);
l_this_.set(l_k, l_v); } }
  dynamic list() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.hist;
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <dynamic>[hxField(l_m, 'f'), hxField(l_m, 't'), ((hxField(l_m, 'pr') == 0) ? '' : HxStr.charAt(' PNBRQK', hxField(l_m, 'pr')))]); } }
return l_g; }
  dynamic begin(dynamic l_m, [dynamic l_d]) { if ((l_m == 'net')) { (this.ss = <dynamic>[0, 1]); }
(this.hist = <dynamic>[]);
(this.was0 = <dynamic>[]);
(this.taken = <dynamic>[<dynamic>[], <dynamic>[]]);
(this.cr.seen = HxStringMap());
super.begin(l_m, l_d);
if ((this.hist.length == 0)) { this.mark(); } }
  dynamic wrap() { return <String, dynamic>{'hist': this.list(), 'n': this.n}; }
  dynamic take(dynamic l_w) { if (((l_w == null) || (hxField(l_w, 'hist') == null))) { return null; }
dynamic l_h = hxField(l_w, 'hist');
dynamic l_k = this.hist.length;
if ((l_h.length == (l_k + 1))) { { dynamic l_last = hxGet(l_h, l_k);
dynamic l_f = hxGet(l_last, 0);
dynamic l_t = hxGet(l_last, 1);
this.replay(l_h);
if ((this.hist.length > l_k)) { { (this.gm = hxGet(this.hist, l_k));
(this.gt = 0);
(this.gp = hxGet(hxField(hxGet(this.was0, l_k), 'b'), hxField(this.gm, 'f')));
this.sounds(this.gm); } } } } else { this.replay(l_h); }
if ((hxField(l_w, 'n') != null)) { (this.n = hxField(l_w, 'n')); } }
  dynamic news(dynamic l_d, dynamic l_same) { if ((((l_d != null) && (hxField(l_d, 'state') != null)) && (hxField(hxField(l_d, 'state'), 'n') == null))) { (hxPut(hxField(l_d, 'state'), 'n', this.n)); }
super.news(l_d, l_same); }
  dynamic rematch() { this.a.keep('chess_save', null);
(this.hist = <dynamic>[]);
(this.was0 = <dynamic>[]);
(this.taken = <dynamic>[<dynamic>[], <dynamic>[]]);
(this.cr.seen = HxStringMap());
super.rematch();
if ((this.mode == 'net')) { (this.ss = <dynamic>[0, 1]); }
this.mark(); }
  dynamic fresh() { (this.sel = (-1));
(this.ms = <dynamic>[]);
(this.drag = null);
(this.hintM = null); }
  dynamic go(dynamic l_m) { this.push(l_m);
super.go(l_m);
this.mark();
(this.undoT = 6);
this.sounds(l_m);
if ((this.mode != 'net')) { this.a.keep('chess_save', ((this.r.result(this.s) != null) ? null : <String, dynamic>{'mode': this.mode, 'hist': this.list()})); } }
  dynamic sounds(dynamic l_m) { this.a.sound(((kg_ChessR.check(this.s, hxField(this.s, 't')) == true) ? 'check' : ((hxField(l_m, 'c') != 0) ? 'battle' : ((hxField(l_m, 'k') == 1) ? 'trumpet' : 'chessmove'))), null); }
  dynamic moved(dynamic l_was, dynamic l_m) { (this.gm = l_m);
(this.gt = 0);
(this.gp = hxGet(hxField(l_was, 'b'), hxField(l_m, 'f'))); }
  dynamic busy() { return (this.gm != null); }
  dynamic step(dynamic l_dt) { if ((this.undoT > 0)) { { (this.undoT = (this.undoT - l_dt));
if ((this.undoT <= 0)) { this.a.touch(); } } }
if (((this.hinting != null) && (this.hinting.done == true))) { { (this.hinting = null);
if ((this.hintM != null)) { { (this.sel = hxField(this.hintM, 'f'));
(this.ms = <dynamic>[this.hintM]);
(this.msg = this.a.T('Try moving this piece to the glowing square.', null));
this.a.sound('good', null); } } } }
if ((this.gm != null)) { { (this.gt = (this.gt + (l_dt * 4)));
if ((this.gt >= 1)) { (this.gm = null); }
super.step(l_dt);
return true; } }
if (!(super.step(l_dt) == true)) { return (this.hinting != null); } else { return true; } }
  dynamic status() { if (((((((this.mode != '') && !(this.over == true)) && (this.msg == '')) && !((this.mode == 'net') && !(this.friendIn == true))) && (kg_ChessR.check(this.s, hxField(this.s, 't')) == true)) && ((this.mode == 'local') || (hxField(this.s, 't') == this.mySide())))) { return this.a.T('Check! Protect your king.', null); }
return super.status(); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_rr) { this.art(((l_x == 0) ? 6 : 12), l_cx, (l_cy + (l_rr * 0.1)), (l_rr * 2.4)); }
  dynamic art(dynamic l_v, dynamic l_cx, dynamic l_cy, dynamic l_q) { (l_v = l_v - 1);
this.p.img('chess.png', ((hxMod(l_v, 6) * 192) + 1), ((hxInt((l_v / 6)) * 232) + 1), 190, 230, (l_cx - (l_q * 0.55)), (l_cy - (l_q * 0.82)), (l_q * 1.1), (l_q * 1.33)); }
  dynamic at(dynamic l_i) { dynamic l_v = ((this.flip() == true) ? (63 - l_i) : l_i);
dynamic l_q = (this.bw / 8);
return <dynamic>[(this.bx + (((l_v & 7) + 0.5) * l_q)), (this.by + (((l_v >> 3) + 0.5) * l_q))]; }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
dynamic l_q = (l_w / 8);
this.a.box((l_x - 8), (l_y - 6), (l_w + 16), (l_h + 18), 10, 1996488704);
this.a.shade((l_x - 8), (l_y - 8), (l_w + 16), (l_h + 16), 10, (-1853105), (-7708390));
{ dynamic l_g = 0;
while ((l_g < 64)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_d = (hxMod(((l_i >> 3) + (l_i & 7)), 2) == 1);
this.a.box((l_x + ((l_i & 7) * l_q)), (l_y + ((l_i >> 3) * l_q)), (l_q + 0.6), (l_q + 0.6), 0, ((l_d == true) ? (-8692057) : (-791854))); } }
dynamic l_sq; l_sq = (dynamic l_i__1, dynamic l_c) { dynamic l_z = l_gthis.at(l_i__1);
l_gthis.a.box((hxGet(l_z, 0) - (l_q / 2)), (hxGet(l_z, 1) - (l_q / 2)), l_q, l_q, 0, l_c); };
if ((this.hist.length > 0)) { { dynamic l_l = hxGet(this.hist, (this.hist.length - 1));
l_sq(hxField(l_l, 'f'), 1441972558);
l_sq(hxField(l_l, 't'), 2012397902); } }
if ((this.sel >= 0)) { l_sq(this.sel, (-1721251936)); }
if (((this.mode != '') && (kg_ChessR.check(this.s, hxField(this.s, 't')) == true))) { { dynamic l_z__1 = this.at(HxArr.indexOf(hxField(this.s, 'b'), ((hxField(this.s, 't') * 6) + 6), null));
this.p.begin();
this.p.arc(hxGet(l_z__1, 0), hxGet(l_z__1, 1), (l_q * 0.7), (l_q * 0.7), 0, 6.283185307179586);
this.p.grad(true, hxGet(l_z__1, 0), hxGet(l_z__1, 1), (l_q * 0.7), 0, <dynamic>[(-855692774), 16722458], <dynamic>[0.2, 1], false); } }
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < 64)) { dynamic l_i__2 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, ((this.flip() == true) ? (63 - l_i__2) : l_i__2)); } }
dynamic l_ord = l_g__1;
dynamic l_hide = ((this.gm != null) ? hxField(this.gm, 't') : (-1));
dynamic l_hr; if (((this.gm != null) && (hxField(this.gm, 'k') == 1))) { { 
l_hr = ((hxField(this.gm, 't') > hxField(this.gm, 'f')) ? (hxField(this.gm, 'f') + 1) : (hxField(this.gm, 'f') - 1)); } } else { l_hr = (-1); }
if (((this.gm != null) && (hxField(this.gm, 'c') != 0))) { { dynamic l_z__2 = this.at(((hxField(this.gm, 'k') == 2) ? (hxField(this.gm, 't') + ((this.gp < 7) ? 8 : (-8))) : hxField(this.gm, 't')));
this.p.save();
this.p.alpha((1 - this.gt));
this.art(hxField(this.gm, 'c'), hxGet(l_z__2, 0), hxGet(l_z__2, 1), l_q);
this.p.restore(); } }
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_ord.length)) { dynamic l_i__3 = hxGet(l_ord, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_v = hxGet(hxField(this.s, 'b'), l_i__3);
if (((((l_v == 0) || (l_i__3 == l_hide)) || (l_i__3 == l_hr)) || ((this.drag != null) && (l_i__3 == this.sel)))) { continue; }
dynamic l_z__3 = this.at(l_i__3);
this.art(l_v, hxGet(l_z__3, 0), hxGet(l_z__3, 1), l_q); } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.ms;
while ((l_g__4 < l_g__5.length)) { dynamic l_m = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_z__4 = this.at(hxField(l_m, 't'));
if ((hxField(l_m, 'c') != 0)) { this.a.ring(hxGet(l_z__4, 0), hxGet(l_z__4, 1), (l_q * 0.44), (-857718742), (l_q * 0.07)); } else { this.a.disc(hxGet(l_z__4, 0), hxGet(l_z__4, 1), (l_q * 0.15), (-1439790249)); } } }
if ((this.gm != null)) { { dynamic l_e = ((this.gt * this.gt) * (3 - (2 * this.gt)));
dynamic l_c__1 = this.at(hxField(this.gm, 'f'));
dynamic l_d__1 = this.at(hxField(this.gm, 't'));
dynamic l_j = ((hxMod((this.gp - 1), 6) == 1) ? ((HxMath.sin((this.gt * 3.141592653589793)) * l_q) * 0.5) : 0);
if ((l_hr >= 0)) { { dynamic l_f = this.at(((hxField(this.gm, 't') > hxField(this.gm, 'f')) ? (hxField(this.gm, 'f') + 3) : (hxField(this.gm, 'f') - 4)));
dynamic l_g__6 = this.at(l_hr);
this.art(hxGet(hxField(this.s, 'b'), l_hr), (hxGet(l_f, 0) + ((hxGet(l_g__6, 0) - hxGet(l_f, 0)) * l_e)), (hxGet(l_f, 1) + ((hxGet(l_g__6, 1) - hxGet(l_f, 1)) * l_e)), l_q); } }
this.art(((this.gt > 0.9) ? hxGet(hxField(this.s, 'b'), hxField(this.gm, 't')) : this.gp), (hxGet(l_c__1, 0) + ((hxGet(l_d__1, 0) - hxGet(l_c__1, 0)) * l_e)), ((hxGet(l_c__1, 1) + ((hxGet(l_d__1, 1) - hxGet(l_c__1, 1)) * l_e)) - l_j), l_q); } }
if (((this.drag != null) && (this.sel >= 0))) { this.art(hxGet(hxField(this.s, 'b'), this.sel), hxGet(this.drag, 0), (hxGet(this.drag, 1) - (l_q * 0.35)), (l_q * 1.2)); }
if ((this.a.h > this.a.w)) { { { dynamic l_l__1 = hxGet(this.taken, ((this.flip() == true) ? 1 : 0));
dynamic l_yy = ((l_y + l_h) + 30);
dynamic l_g__7 = kg_U.min(20, (l_w / (l_l__1.length + 1)));
{ dynamic l_g__8 = 0;
dynamic l_g__9 = l_l__1.length;
while ((l_g__8 < l_g__9)) { dynamic l_i__4 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
this.art(hxGet(l_l__1, l_i__4), ((l_x + 12) + (l_i__4 * l_g__7)), (l_yy + 6), 24); } } }
{ dynamic l_l__2 = hxGet(this.taken, ((this.flip() == true) ? 0 : 1));
dynamic l_yy__1 = (l_y - 24);
dynamic l_g__10 = kg_U.min(20, (l_w / (l_l__2.length + 1)));
{ dynamic l_g__11 = 0;
dynamic l_g__12 = l_l__2.length;
while ((l_g__11 < l_g__12)) { dynamic l_i__5 = hxPost(l_g__11, l_g__11 = l_g__11 + 1);
this.art(hxGet(l_l__2, l_i__5), ((l_x + 12) + (l_i__5 * l_g__10)), (l_yy__1 + 6), 24); } } } } }
if ((((((this.mode != '') && (this.mode != 'net')) && !(this.over == true)) && (this.hist.length > 0)) && (this.a.card == null))) { { dynamic l_ww = 120.0;
dynamic l_yy__2 = ((this.a.h > this.a.w) ? kg_U.min(((l_y + l_h) + 50), ((this.a.h - this.a.bottom) - 84)) : ((l_y + l_h) - 40));
this.a.btn(hxAdd('↶ ', this.a.T('Undo', null)), ((this.a.h > this.a.w) ? ((this.a.w / 2) - (l_ww / 2)) : ((this.a.w - l_ww) - 12)), l_yy__2, l_ww, 38, this.undo, false, null); } } }
  dynamic undo() { if ((((this.busy() == true) || (this.over == true)) || (this.hist.length == 0))) { return null; }
(this.thinking = null);
dynamic l_k = ((((this.mode == 'cpu') && (hxField(this.s, 't') == 0)) && (this.hist.length > 1)) ? 2 : 1);
{ dynamic l_g = 0;
dynamic l_g__1 = l_k;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_key = kg_ChessR.keyOf(this.s);
{ dynamic l_this_ = this.cr.seen;
dynamic l_v = (this.cr.seen.get(l_key) - 1);
l_this_.set(l_key, l_v); }
(this.s = HxArr.pop(this.was0));
dynamic l_m = HxArr.pop(this.hist);
if ((hxField(l_m, 'c') != 0)) { HxArr.pop(hxGet(this.taken, hxField(this.s, 't'))); } } }
this.fresh();
(this.undoT = 0);
if ((this.mode != 'net')) { this.a.keep('chess_save', ((this.hist.length == 0) ? null : <String, dynamic>{'mode': this.mode, 'hist': this.list()})); }
this.a.sound('tap', null);
this.a.touch(); }
  dynamic menu() { dynamic l_gthis = this;
dynamic l_o = super.menu();
if (((this.can() == true) && (this.mode != ''))) { HxArr.push(l_o, <String, dynamic>{'t': hxAdd('💡 ', this.a.T('Hint', null)), 'f': () { l_gthis.a.shut();
if ((l_gthis.hinting != null)) { return null; }
dynamic l_st = l_gthis.s;
(l_gthis.hinting = (kg_Job()..nw_kg_Job(() { (l_gthis.hintM = l_gthis.cr.ai(l_st, 'hard')); })));
l_gthis.p.job(l_gthis.hinting); }}); }
HxArr.push(l_o, <String, dynamic>{'t': hxAdd('📖 ', this.a.T('Meet the pieces and how they move', null)), 'f': () { l_gthis.meet(6); }});
return l_o; }
  dynamic help() { return ''; }
  dynamic meet(dynamic l_v) { dynamic l_gthis = this;
dynamic l_V = hxGet(kg_Chess.VERSE, l_v);
dynamic l_t = this.p.verse(hxGet(l_V, 0), hxGet(l_V, 1), hxGet(l_V, 2), hxGet(l_V, 3));
dynamic l_ordr = <dynamic>[6, 5, 3, 2, 4, 1, 12, 11, 9, 8, 10, 7];
dynamic l_i = HxArr.indexOf(l_ordr, l_v, null);
dynamic l_tmp = this.a;
dynamic l_tmp__1 = hxAdd(hxAdd(this.a.T(hxGet(kg_Chess.NAME, l_v), null), ' · '), this.a.T(hxGet(kg_Chess.ROLE, (hxMod((l_v - 1), 6) + 1)), null));
dynamic l_tmp__2 = this.a.T(hxGet(kg_Chess.HOW, l_v), null);
dynamic l_tmp__3 = <String, dynamic>{'t': hxAdd(this.a.T('Next', null), ' →'), 'f': () { l_gthis.meet(hxGet(l_ordr, hxMod((l_i + 1), 12))); }, 'main': true};
l_tmp.show('', l_tmp__1, hxAdd(l_tmp__2, (((l_t == null) || (l_t == '')) ? '' : hxAdd(hxAdd('\n\n“', l_t), '”'))), <dynamic>[l_tmp__3, <String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': false}], this.a.shut, <String, dynamic>{'h': 130, 'd': (dynamic l_x, dynamic l_y, dynamic l_w) { l_gthis.art(l_v, (l_x + (l_w / 2)), (l_y + 86), 100); }}); }
  dynamic rulesCard() { this.meet(6); }
  dynamic finish(dynamic l_e) { super.finish(l_e);
dynamic l_V = ((hxField(l_e, 'w') < 0) ? <dynamic>['Ephesians', 6, 13, 13] : ((hxField(l_e, 'w') == 0) ? <dynamic>['James', 4, 7, 7] : <dynamic>['John', 16, 33, 33]));
dynamic l_good = (hxField(l_e, 'w') == 0);
dynamic l_t = this.p.verse(hxGet(l_V, 0), hxGet(l_V, 1), hxGet(l_V, 2), hxGet(l_V, 3));
if ((hxField(l_e, 'text') == null)) { (hxPut(l_e, 'text', this.a.T((() { if ((l_good == true)) { { 
return ((this.mode == 'cpu') ? 'You trapped the devil’s king. Resist the devil, and he will flee from you!' : 'The side of good wins the battle!'); } } else { return 'Christ has already overcome the world. Put on the whole armour of God and try again!'; } })(), null))); }
if (((l_t != null) && (l_t != ''))) { (hxPut(l_e, 'text', hxAdd(hxField(l_e, 'text'), hxAdd(hxAdd('\n\n“', l_t), '”')))); }
this.a.keep('chess_save', null); }
  dynamic cell(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / (this.bw / 8)));
dynamic l_q = HxMath.floor(((l_y - this.by) / (this.bw / 8)));
if (((((l_c < 0) || (l_q < 0)) || (l_c > 7)) || (l_q > 7))) { return (-1); }
dynamic l_i = ((l_q * 8) + l_c);
if ((this.flip() == true)) { return (63 - l_i); } else { return l_i; } }
  dynamic to(dynamic l_i) { dynamic l_gthis = this;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.ms;
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_m, 't') == l_i)) { HxArr.push(l_g, l_m); } } }
dynamic l_h = l_g;
if ((l_h.length == 0)) { return false; }
if ((l_h.length > 1)) { { dynamic l_tmp = this.a;
dynamic l_tmp__1 = this.a.T('Your soldier reached the end! Choose what it becomes:', null);
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_h.length)) { dynamic l_m__1 = hxGet(l_h, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_k = l_m__1;
HxArr.push(l_g__3, <String, dynamic>{'t': this.a.T(hxGet(kg_Chess.NAME, ((hxField(this.s, 't') * 6) + hxField(l_k, 'pr'))), null), 'f': () { l_gthis.a.shut();
l_gthis.play(l_k); }, 'main': (hxField(l_k, 'pr') == 5)}); } }
l_tmp.show('', l_tmp__1, '', l_g__3, this.a.shut, null); } } else { this.play(hxGet(l_h, 0)); }
return true; }
  dynamic down(dynamic l_x, dynamic l_y) { if (!(this.can() == true)) { return null; }
dynamic l_i = this.cell(l_x, l_y);
if ((l_i < 0)) { { this.fresh();
return null; } }
if (((this.sel >= 0) && (this.to(l_i) == true))) { return null; }
this.fresh();
(this.msg = '');
dynamic l_v = hxGet(hxField(this.s, 'b'), l_i);
if (((l_v != 0) && (((l_v < 7) ? 0 : 1) == hxField(this.s, 't')))) { { (this.sel = l_i);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.r.legal(this.s);
while ((l_g__1 < l_g__2.length)) { dynamic l_m = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_m, 'f') == l_i)) { HxArr.push(l_g, l_m); } } }
(this.ms = l_g);
(this.drag = null);
this.a.sound('tap', 0.5); } } }
  dynamic move(dynamic l_x, dynamic l_y) { if (((this.sel >= 0) && (this.can() == true))) { { dynamic l_z = this.at(this.sel);
if (((this.drag != null) || (kg_U.hyp((l_x - hxGet(l_z, 0)), (l_y - hxGet(l_z, 1))) > ((this.bw / 8) * 0.55)))) { (this.drag = <dynamic>[l_x, l_y]); } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.drag == null)) { return null; }
(this.drag = null);
dynamic l_i = this.cell(l_x, l_y);
if (((l_i >= 0) && (this.sel >= 0))) { this.to(l_i); } }
  void nw_kg_Chess(dynamic l_a) { (this.cr = (kg_ChessR()..nw_kg_ChessR()));
nw_kg_Duo(l_a, 'chess', this.cr, <dynamic>['The side of good', 'The side of evil']);
(this.cr.tr = (dynamic l_s) { return l_a.T(l_s, null); });
(this.flips = true);
(this.bg0 = (-11912594));
(this.bg1 = (-15069136));
(this.tap = '');
(this.delay = 0.5); }
}
class kg_Fill {
  static dynamic nil(dynamic l_n) { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
HxArr.push(l_o, 0.0); } }
return l_o; }
  static dynamic no(dynamic l_n) { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
HxArr.push(l_o, false); } }
return l_o; }
  static dynamic nul(dynamic l_n) { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
HxArr.push(l_o, 0); } }
return l_o; }
}
class kg_Net {
  static dynamic POST = '/wp-admin/admin-ajax.php';
  static dynamic FILES = '/wp-content/uploads/kjt-mp/';
  static dynamic at(dynamic l_o, dynamic l_k) { if ((l_o == null)) { return null; }
if (((l_o is List) == true)) { { dynamic l_l = l_o;
if ((l_k < l_l.length)) { return hxGet(l_l, l_k); } else { return null; } } }
return HxReflect.field(l_o, hxAdd('', l_k)); }
  static dynamic sat(dynamic l_d, dynamic l_k) { if ((l_d == null)) { return false; }
dynamic l_v = kg_Net.at(hxField(l_d, 'seats'), l_k);
dynamic l_t = ((l_v == null) ? '' : HxStd.string(l_v));
if ((l_t != '1')) { return (l_t == 'true'); } else { return true; } }
  static dynamic named(dynamic l_o) { dynamic l_r = <String, dynamic>{};
{ { dynamic l_v = kg_Net.at(l_o, 0);
if ((l_v != null)) { HxReflect.setField(l_r, hxAdd('', 0), l_v); } }
{ dynamic l_v__1 = kg_Net.at(l_o, 1);
if ((l_v__1 != null)) { HxReflect.setField(l_r, hxAdd('', 1), l_v__1); } }
{ dynamic l_v__2 = kg_Net.at(l_o, 2);
if ((l_v__2 != null)) { HxReflect.setField(l_r, hxAdd('', 2), l_v__2); } }
{ dynamic l_v__3 = kg_Net.at(l_o, 3);
if ((l_v__3 != null)) { HxReflect.setField(l_r, hxAdd('', 3), l_v__3); } } }
return l_r; }
  static dynamic files(dynamic l_a) { dynamic l_f = l_a.p.get('mpfiles');
if (((l_f == null) || (l_f == ''))) { return '/wp-content/uploads/kjt-mp/'; } else { return l_f; } }
  static dynamic two(dynamic l_c) { if ((l_c.length == 6)) { return hxAdd(hxAdd(HxStr.substr(l_c, 0, 3), ' '), HxStr.substr(l_c, 3, null)); } else { return l_c; } }
  dynamic a;
  dynamic names = <dynamic>[];
  dynamic n = 0;
  dynamic on = false;
  dynamic every = 0.0;
  dynamic s;
  dynamic cb;
  dynamic fails = 0;
  dynamic post(dynamic l_d, dynamic l_ok, dynamic l_no) { dynamic l_gthis = this;
dynamic l_q = 'action=kjt_mp';
{ dynamic l_g = 0;
dynamic l_g__1 = HxReflect.fields(l_d);
while ((l_g < l_g__1.length)) { dynamic l_k = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_v = HxReflect.field(l_d, l_k);
(l_q = hxAdd(l_q, hxAdd(hxAdd(hxAdd('&', l_k), '='), HxStringTools.urlEncode((((l_v is String) == true) ? l_v : (((l_v is int) == true) ? HxStd.string(l_v) : HxJsonPrinter.print(l_v, null, null))))))); } }
this.a.p.http('/wp-admin/admin-ajax.php', l_q, (kg_Got()..nw_kg_Got((dynamic l_st, dynamic l_b) { l_gthis.a.guard(() { dynamic l_j = null;
try { { (l_j = HxJsonParser(l_b).doParse()); } } catch (l_g__2) { {  } }
if (((l_j != null) && (hxField(l_j, 'success') == true))) { l_ok(hxField(l_j, 'data')); } else { l_no(((((l_j != null) && (hxField(l_j, 'data') != null)) && (hxField(hxField(l_j, 'data'), 'why') != null)) ? hxField(hxField(l_j, 'data'), 'why') : 'net'), (((l_j != null) && (hxField(l_j, 'data') != null)) ? hxField(hxField(l_j, 'data'), 'data') : null)); }
l_gthis.a.touch(); }); }))); }
  dynamic saved(dynamic l_g) { dynamic l_x = this.a.kept(hxAdd('mp_', l_g));
if (((l_x != null) && (hxField(l_x, 'code') != null))) { return l_x; } else { return null; } }
  dynamic myName() { dynamic l_n = this.a.p.get('myname');
if ((l_n == null)) { return ''; } else { return l_n; } }
  dynamic hold(dynamic l_x, dynamic l_g) { dynamic l_s = <String, dynamic>{'code': hxField(l_x, 'code'), 'key': hxField(l_x, 'key'), 'seat': hxField(l_x, 'seat'), 'v': hxField(l_x, 'v'), 'game': l_g, 'id': ((hxField(l_x, 'id') == null) ? '' : hxField(l_x, 'id'))};
this.a.keep(hxAdd('mp_', l_g), l_s);
return l_s; }
  dynamic places = 2;
  dynamic create(dynamic l_g, dynamic l_state, dynamic l_ok, dynamic l_no) { dynamic l_gthis = this;
this.post(<String, dynamic>{'op': 'new', 'game': l_g, 'state': l_state, 'seats': this.places, 'name': this.myName()}, (dynamic l_x) { l_ok(l_gthis.hold(l_x, l_g)); }, (dynamic l_w, dynamic l_p_) { l_no(l_gthis.why(l_w)); }); }
  dynamic join(dynamic l_g, dynamic l_code, dynamic l_ok, dynamic l_no) { dynamic l_gthis = this;
this.post(<String, dynamic>{'op': 'join', 'code': l_code, 'game': l_g, 'name': this.myName()}, (dynamic l_x) { if ((hxField(l_x, 'game') != l_g)) { l_no(l_gthis.why('other')); } else { l_ok(l_gthis.hold(l_x, l_g), hxField(l_x, 'data')); } }, (dynamic l_w, dynamic l_p_) { l_no(l_gthis.why(l_w)); }); }
  dynamic get(dynamic l_s, dynamic l_ok, dynamic l_no) { dynamic l_gthis = this;
hxPost(this.n, this.n = this.n + 1);
this.a.p.http(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(kg_Net.files(this.a), hxField(l_s, 'code')), '.json?n='), this.n), '-'), hxInt((HxMath.random() * 1e6))), '', (kg_Got()..nw_kg_Got((dynamic l_st, dynamic l_b) { l_gthis.a.guard(() { if ((l_st == 200)) { { dynamic l_j = null;
try { { (l_j = HxJsonParser(l_b).doParse()); } } catch (l_g) { {  } }
if ((l_j != null)) { { l_ok(l_j);
l_gthis.a.touch();
return null; } } } }
if ((l_st == 404)) { { l_gthis.post(<String, dynamic>{'op': 'get', 'code': hxField(l_s, 'code')}, l_ok, (dynamic l_w, dynamic l_p_) { if ((l_w == 'gone')) { l_gthis.a.keep(hxAdd('mp_', hxField(l_s, 'game')), null); }
l_no(l_w); });
return null; } }
l_no('net');
l_gthis.a.touch(); }); }))); }
  dynamic put(dynamic l_s, dynamic l_state, dynamic l_ok, dynamic l_late_, dynamic l_no) { dynamic l_gthis = this;
this.post(<String, dynamic>{'op': 'put', 'code': hxField(l_s, 'code'), 'key': hxField(l_s, 'key'), 'seat': hxField(l_s, 'seat'), 'v': hxField(l_s, 'v'), 'state': l_state}, (dynamic l_r) { (hxPut(l_s, 'v', hxField(l_r, 'v')));
l_gthis.a.keep(hxAdd('mp_', hxField(l_s, 'game')), l_s);
l_ok(); }, (dynamic l_w, [dynamic l_d]) { if (((l_w == 'late') && (l_d != null))) { { (hxPut(l_s, 'v', hxField(l_d, 'v')));
l_late_(l_d); } } else { l_no(l_gthis.why(l_w)); } }); }
  dynamic update(dynamic l_s, dynamic l_f, dynamic l_ok, dynamic l_no, [dynamic l_tries]) { l_tries ??= 0; dynamic l_gthis = this;
this.get(l_s, (dynamic l_d) { (hxPut(l_s, 'v', hxField(l_d, 'v')));
dynamic l_st = l_f(hxField(l_d, 'state'));
l_gthis.put(l_s, l_st, () { (hxPut(l_d, 'state', l_st));
l_ok(l_d); }, (dynamic l_p_) { if ((l_tries < 5)) { l_gthis.update(l_s, l_f, l_ok, l_no, (l_tries + 1)); } else { l_no(l_gthis.why('net')); } }, l_no); }, (dynamic l_w) { l_no(l_gthis.why(l_w)); }); }
  dynamic watch(dynamic l_s, dynamic l_cb) { (this.s = l_s);
(this.cb = l_cb);
(this.on = true);
(this.every = 0); }
  dynamic stop() { (this.on = false); }
  dynamic step(dynamic l_dt) { dynamic l_gthis = this;
if (!(this.on == true)) { return null; }
(this.every = (this.every - l_dt));
if ((this.every > 0)) { return null; }
(this.every = 9e9);
dynamic l_me = this.s;
this.get(this.s, (dynamic l_d) { if ((!(l_gthis.on == true) || (l_me != l_gthis.s))) { return null; }
(l_gthis.fails = 0);
(l_gthis.every = 2.5);
if (((((hxField(l_d, 'ids') != null) && (hxField(l_gthis.s, 'id') != '')) && (hxGet(hxField(l_d, 'ids'), hxField(l_gthis.s, 'seat')) != null)) && (hxGet(hxField(l_d, 'ids'), hxField(l_gthis.s, 'seat')) != hxField(l_gthis.s, 'id')))) { { (l_gthis.on = false);
l_gthis.a.keep(hxAdd('mp_', hxField(l_gthis.s, 'game')), null);
l_gthis.a.say(l_gthis.a.T('This game now goes on on your other device.', null), 6);
l_gthis.cb(null, false);
return null; } }
(l_gthis.names = <dynamic>[]);
if ((hxField(l_d, 'names') != null)) { { dynamic l_l = hxField(l_d, 'names');
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_x = hxGet(l_l, l_g);
(l_g = l_g + 1);
HxArr.push(l_gthis.names, ((l_x == null) ? '' : HxStd.string(l_x))); } } } }
dynamic l_v = hxField(l_d, 'v');
if ((l_v > hxField(l_gthis.s, 'v'))) { { (hxPut(l_gthis.s, 'v', l_v));
l_gthis.a.keep(hxAdd('mp_', hxField(l_gthis.s, 'game')), l_gthis.s);
l_gthis.cb(l_d, false); } } else { l_gthis.cb(l_d, true); } }, (dynamic l_w) { if ((l_me != l_gthis.s)) { return null; }
hxPost(l_gthis.fails, l_gthis.fails = l_gthis.fails + 1);
if ((l_w == 'gone')) { { (l_gthis.on = false);
l_gthis.cb(null, false); } }
(l_gthis.every = HxMath.min(15, (2.5 * (l_gthis.fails + 1)))); }); }
  dynamic friend() { dynamic l_n = (((this.names.length > 1) && (this.s != null)) ? hxGet(this.names, (1 - hxField(this.s, 'seat'))) : '');
if (((l_n == '') || (l_n == null))) { return this.a.T('Your friend', null); } else { return l_n; } }
  dynamic why(dynamic l_w) { dynamic l_tmp;
{ final s_1 = l_w; if (s_1 == 'busy') { (l_tmp = 'Too many new games just now. Try again in a little while.'); } else if (s_1 == 'code' || s_1 == 'gone') { (l_tmp = 'No game has this code. Check the code, or start a new game.'); } else if (s_1 == 'full') { (l_tmp = 'This game is already full.'); } else if (s_1 == 'key') { (l_tmp = 'This game now goes on on your other device.'); } else if (s_1 == 'move') { (l_tmp = 'This move code is not valid any more. Make a new one on your other device.'); } else if (s_1 == 'other') { (l_tmp = 'This code is for a different game.'); } else if (s_1 == 'rude') { (l_tmp = 'Please choose a kind name.'); } else { (l_tmp = 'There is no internet connection. Playing with a friend online needs the internet on both phones.'); } }
return this.a.T(l_tmp, null); }
  dynamic share(dynamic l_g, dynamic l_code) { this.a.p.share(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Play with me! Game code:', null), ' '), l_code), '\nhttps://knowingjesus.today/fun-and-games/?kg_join='), l_code), '#play-'), l_g)); }
  dynamic choose(dynamic l_g, dynamic l_fresh, dynamic l_go, dynamic l_backTo) { dynamic l_gthis = this;
dynamic l_b = <dynamic>[];
dynamic l_old = this.saved(l_g);
dynamic l_err; l_err = (dynamic l_w) { l_backTo();
l_gthis.a.say(l_w, 5); };
dynamic l_wait; l_wait = () { l_gthis.a.show('🌐', l_gthis.a.T('One moment…', null), '', <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Back', null), 'f': l_backTo, 'main': false}], l_backTo, null); };
if ((this.a.joining != '')) { { dynamic l_c = this.a.joining;
(this.a.joining = '');
l_wait();
if (((l_old != null) && (hxField(l_old, 'code') == l_c))) { this.get(l_old, (dynamic l_d) { (hxPut(l_old, 'v', hxField(l_d, 'v')));
l_gthis.a.shut();
l_go(l_old, l_d); }, (dynamic l_w__1) { l_err(l_gthis.why(l_w__1)); }); } else { this.join(l_g, l_c, (dynamic l_s, dynamic l_d__1) { l_gthis.a.shut();
l_go(l_s, l_d__1); }, l_err); }
return null; } }
if ((l_old != null)) { HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(hxAdd('↻ ', this.a.T('Continue the online game', null)), ' '), kg_Net.two(hxField(l_old, 'code'))), 'f': () { l_wait();
l_gthis.get(l_old, (dynamic l_d__2) { (hxPut(l_old, 'v', hxField(l_d__2, 'v')));
l_gthis.a.shut();
l_go(l_old, l_d__2); }, (dynamic l_w__2) { l_err(l_gthis.why(l_w__2)); }); }, 'main': true}); }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('➕ ', this.a.T('Start a new game', null)), 'f': () { l_wait();
dynamic l_st = l_fresh();
l_gthis.create(l_g, l_st, (dynamic l_s__1) { l_gthis.a.shut();
l_go(l_s__1, <String, dynamic>{'seats': <dynamic>[1, 0], 'state': l_st}); }, l_err); }, 'main': (l_old == null)});
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(hxAdd('🔑 ', this.a.T('Join', null)), ' · '), this.a.T('Game code', null)), 'f': () { l_gthis.a.type(hxAdd(l_gthis.a.T('Game code', null), ' (ABC 123)'), '', 9, (dynamic l_c__1) { (l_c__1 = HxEReg('[^A-Z0-9]', 'g').replace(HxStr.toUpperCase(l_c__1), ''));
if (((l_c__1.length != 6) && (l_c__1.length != 8))) { { l_gthis.a.say(l_gthis.a.T('The code has 6 letters and numbers.', null), null);
return null; } }
l_wait();
l_gthis.join(l_g, l_c__1, (dynamic l_s__2, dynamic l_d__3) { l_gthis.a.shut();
l_go(l_s__2, l_d__3); }, l_err); }, null); }, 'main': false});
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd('🙂 ', this.a.T('Your name', null)), ((this.myName() == '') ? '' : hxAdd(': ', this.myName()))), 'f': () { l_gthis.a.type(l_gthis.a.T('Your name', null), l_gthis.myName(), 16, (dynamic l_c__2) { l_gthis.a.p.set('myname', l_c__2);
l_gthis.choose(l_g, l_fresh, l_go, l_backTo); }, null); }, 'main': false});
HxArr.push(l_b, <String, dynamic>{'t': this.a.T('Back', null), 'f': l_backTo, 'main': false});
this.a.show('🌐', this.a.T('Play with a friend online', null), this.a.T('On two phones, near or far. Both need the internet. No account is needed.', null), l_b, l_backTo, null); }
  void nw_kg_Net(dynamic l_a) { (this.a = l_a); }
}
class kg_Sudoku extends kg_Puzzle {
  dynamic val = <dynamic>[];
  dynamic given = <dynamic>[];
  dynamic notes = <dynamic>[];
  dynamic sel = (-1);
  dynamic pen = false;
  dynamic hist = <dynamic>[];
  dynamic hints = 0;
  dynamic miss = 0;
  dynamic job;
  dynamic made;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic q = 0.0;
  dynamic flash = 0.0;
  dynamic flashed = <dynamic>[];
  dynamic start() { dynamic l_gthis = this;
if ((this.ch != null)) { { this.ready();
return null; } }
dynamic l_k = ((this.race == null) ? this.a.kept(hxAdd('sudoku.', this.a.level)) : null);
if (((l_k != null) && (hxField(l_k, 'sol') != null))) { { (this.ch = l_k);
this.ready();
(this.val = hxField(l_k, 'val'));
(this.notes = hxField(l_k, 'notes'));
(this.clockT = hxField(l_k, 't'));
(this.hints = hxField(l_k, 'hints'));
(this.miss = hxField(l_k, 'miss'));
return null; } }
dynamic l_l = this.a.level;
(this.job = (kg_Job()..nw_kg_Job(() { (l_gthis.made = kg_SudokuMaker.make(l_l)); })));
this.p.job(this.job); }
  dynamic ready() { dynamic l_g = hxField(this.ch, 'grid');
(this.val = HxArr.copy(l_g));
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_g.length)) { dynamic l_v = hxGet(l_g, l_g__2);
(l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, (l_v != 0)); } }
(this.given = l_g__1);
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < 81)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
HxArr.push(l_g__3, 0); } }
(this.notes = l_g__3);
(this.sel = (-1)); }
  dynamic keep(dynamic l_on) { if ((this.race == null)) { this.a.keep(hxAdd('sudoku.', this.a.level), ((l_on == true) ? <String, dynamic>{'grid': hxField(this.ch, 'grid'), 'sol': hxField(this.ch, 'sol'), 'val': this.val, 'notes': this.notes, 't': hxInt(this.clockT), 'hints': this.hints, 'miss': this.miss} : null)); } }
  dynamic leave() { if ((((this.ch != null) && !(this.ended == true)) && ((this.hist.length + this.hints) > 0))) { this.keep(true); } }
  dynamic step(dynamic l_dt) { if ((this.job != null)) { { if ((this.job.done == true)) { { (this.job = null);
(this.ch = this.made);
this.ready(); } }
return true; } }
if ((this.flash > 0)) { { (this.flash = (this.flash - l_dt));
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic help() { return this.a.T('Fill every row, column and square with the numbers 1 to 9.', null); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-13279105), (-15390147));
if ((this.ch == null)) { { this.a.txt(this.a.T(((this.a.level == 'ultra') ? 'Preparing an Ultra Hard puzzle… this can take a few seconds.' : 'Preparing your puzzle…'), null), (l_w / 2), (l_h / 2), 18, (-1), true, 0, (l_w - 30));
this.p.save();
this.p.move((l_w / 2), ((l_h / 2) + 50));
this.p.turn((this.a.now * 4));
this.p.begin();
this.p.arc(0, 0, 16, 16, 0, 4.5);
this.p.stroke((-868018), 4);
this.p.restore();
return null; } }
dynamic l_wide = (l_w > l_h);
dynamic l_tp = this.head(((this.race != null) ? this.a.T('A hint adds 30 seconds', null) : this.a.levelName(this.a.level)), l_w, null);
dynamic l_side = ((l_wide == true) ? kg_U.max(210, (l_w * 0.3)) : 0.0);
dynamic l_S = kg_U.min(((l_w - l_side) - 20), (((l_h - l_tp) - this.a.bottom) - ((l_wide == true) ? 12 : 190)));
(this.q = (l_S / 9));
(this.bx = ((l_wide == true) ? (((l_w - l_side) - l_S) / 2) : ((l_w - l_S) / 2)));
(this.by = (l_tp + ((l_wide == true) ? kg_U.max(0, (((((l_h - l_tp) - this.a.bottom) - l_S) / 2) - 4)) : kg_U.max(0, (((((l_h - l_tp) - this.a.bottom) - l_S) - 176) / 3)))));
dynamic l_sv = ((this.sel >= 0) ? hxGet(this.val, this.sel) : 0);
this.a.box((this.bx - 5), (this.by - 3), (l_S + 10), (l_S + 12), 12, 1426063360);
this.a.box((this.bx - 5), (this.by - 5), (l_S + 10), (l_S + 10), 12, (-14730414));
{ dynamic l_g = 0;
while ((l_g < 81)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = (this.bx + (hxMod(l_i, 9) * this.q));
dynamic l_y = (this.by + (hxInt((l_i / 9)) * this.q));
dynamic l_v = hxGet(this.val, l_i);
dynamic l_sol = hxGet(hxField(this.ch, 'sol'), l_i);
dynamic l_bad = ((!(hxGet(this.given, l_i) == true) && (l_v != 0)) && (l_v != l_sol));
dynamic l_peer;
if (((this.a.level == 'easy') && (this.sel >= 0))) { { if (!((hxInt((l_i / 9)) == hxInt((this.sel / 9))) || (hxMod(l_i, 9) == hxMod(this.sel, 9)))) { { dynamic l_peer__1 = ((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3)));
dynamic l_i__1 = this.sel;
(l_peer = (l_peer__1 == ((hxInt((hxInt((l_i__1 / 9)) / 3)) * 3) + hxInt((hxMod(l_i__1, 9) / 3))))); } } else { (l_peer = true); } } } else { (l_peer = false); }
this.a.box((l_x + 0.5), (l_y + 0.5), (this.q - 1), (this.q - 1), 3, ((l_i == this.sel) ? (-8054) : (((l_sv != 0) && (l_v == l_sv)) ? (-3902) : (((this.flash > 0) && (HxArr.indexOf(this.flashed, l_i, null) >= 0)) ? (-4200251) : ((l_peer == true) ? (-1839369) : ((hxMod(((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3))), 2) == 0) ? (-1) : (-657157)))))));
if ((l_v != 0)) { this.a.txt(hxAdd('', l_v), (l_x + (this.q / 2)), (l_y + (this.q / 2)), (this.q * 0.6), ((l_bad == true) ? (-4179669) : ((hxGet(this.given, l_i) == true) ? (-14996678) : (-13865048))), true, null, null); } else { if ((hxGet(this.notes, l_i) != 0)) { { dynamic l_g__1 = 1;
while ((l_g__1 < 10)) { dynamic l_d = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if (((hxGet(this.notes, l_i) & hxShl(1, l_d)) != 0)) { this.a.txt(hxAdd('', l_d), (l_x + (this.q * (0.2 + (hxMod((l_d - 1), 3) * 0.3)))), (l_y + (this.q * (0.2 + (hxInt(((l_d - 1) / 3)) * 0.3)))), (this.q * 0.25), (-10850171), true, null, null); } } } } } } }
{ { this.a.box(((this.bx + (3 * this.q)) - 1.3), this.by, 2.6, l_S, 0, (-14730414));
this.a.box(this.bx, ((this.by + (3 * this.q)) - 1.3), l_S, 2.6, 0, (-14730414)); }
{ this.a.box(((this.bx + (6 * this.q)) - 1.3), this.by, 2.6, l_S, 0, (-14730414));
this.a.box(this.bx, ((this.by + (6 * this.q)) - 1.3), l_S, 2.6, 0, (-14730414)); } }
dynamic l_g__2 = <dynamic>[];
{ HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 9); }
dynamic l_left = l_g__2;
{ dynamic l_g__3 = 0;
while ((l_g__3 < 81)) { dynamic l_i__2 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if (((hxGet(this.val, l_i__2) != 0) && (hxGet(this.val, l_i__2) == hxGet(hxField(this.ch, 'sol'), l_i__2)))) { { dynamic l_left__1 = l_left;
dynamic l_tmp = hxGet(this.val, l_i__2);
hxPost(hxGet(l_left__1, l_tmp), hxSet(l_left__1, l_tmp, hxGet(l_left__1, l_tmp) - 1)); } } } }
dynamic l_dig; l_dig = (dynamic l_d__1, dynamic l_x__1, dynamic l_y__1, dynamic l_u, dynamic l_v__1) { l_gthis.p.save();
if ((hxGet(l_left, l_d__1) <= 0)) { l_gthis.p.alpha(0.3); }
l_gthis.a.btn(hxAdd('', l_d__1), l_x__1, l_y__1, l_u, l_v__1, () { l_gthis.input(l_d__1); }, true, null);
if ((hxGet(l_left, l_d__1) > 0)) { l_gthis.a.txt(hxAdd('', hxGet(l_left, l_d__1)), ((l_x__1 + l_u) - 9), (l_y__1 + 11), 10, (-1440080067), true, null, null); }
l_gthis.p.restore(); };
dynamic l_tl_0_t = hxAdd('✏️ ', this.a.T('Notes', null));
dynamic l_tl_0_f; l_tl_0_f = () { (l_gthis.pen = !(l_gthis.pen == true));
l_gthis.a.sound('tap', null); };
dynamic l_tl_1_t = hxAdd('⌫ ', this.a.T('Erase', null));
dynamic l_tl_1_f = this.erase;
dynamic l_tl_2_t = hxAdd('↶ ', this.a.T('Undo', null));
dynamic l_tl_2_f = this.undo;
dynamic l_tl_3_t = hxAdd('💡 ', this.a.T('Hint', null));
dynamic l_tl_3_f = this.hint;
if ((l_wide == true)) { { dynamic l_x__2 = (l_w - l_side);
dynamic l_u__1 = ((l_side - 30) / 3);
dynamic l_v__2 = kg_U.min(l_u__1, (((l_h - l_tp) - 130) / 3));
{ dynamic l_g__4 = 1;
while ((l_g__4 < 10)) { dynamic l_d__2 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
l_dig(l_d__2, (l_x__2 + (hxMod((l_d__2 - 1), 3) * (l_u__1 + 6))), (l_tp + (hxInt(((l_d__2 - 1) / 3)) * (l_v__2 + 6))), l_u__1, l_v__2); } }
{ this.a.btn(l_tl_0_t, (l_x__2 + (hxMod(0, 2) * ((l_side / 2) - 4))), ((l_tp + (3 * (l_v__2 + 6))) + 6), ((l_side / 2) - 10), 44, l_tl_0_f, this.pen, null);
this.a.btn(l_tl_1_t, (l_x__2 + (hxMod(1, 2) * ((l_side / 2) - 4))), ((l_tp + (3 * (l_v__2 + 6))) + 6), ((l_side / 2) - 10), 44, l_tl_1_f, false, null);
this.a.btn(l_tl_2_t, (l_x__2 + (hxMod(2, 2) * ((l_side / 2) - 4))), (((l_tp + (3 * (l_v__2 + 6))) + 6) + 50), ((l_side / 2) - 10), 44, l_tl_2_f, false, null);
this.a.btn(l_tl_3_t, (l_x__2 + (hxMod(3, 2) * ((l_side / 2) - 4))), (((l_tp + (3 * (l_v__2 + 6))) + 6) + 50), ((l_side / 2) - 10), 44, l_tl_3_f, false, null); } } } else { { dynamic l_y__2 = ((this.by + l_S) + 20);
dynamic l_u__2 = (((l_w - 20) - 32) / 9);
dynamic l_v__3 = kg_U.min(58, (l_u__2 * 1.4));
{ l_dig(1, (10 + (0 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(2, (10 + (l_u__2 + 4)), l_y__2, l_u__2, l_v__3);
l_dig(3, (10 + (2 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(4, (10 + (3 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(5, (10 + (4 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(6, (10 + (5 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(7, (10 + (6 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(8, (10 + (7 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3);
l_dig(9, (10 + (8 * (l_u__2 + 4))), l_y__2, l_u__2, l_v__3); }
(l_y__2 = (l_y__2 + (l_v__3 + 14)));
dynamic l_z = (((l_w - 20) - 18) / 4);
{ this.a.btn(l_tl_0_t, (10 + (0 * (l_z + 6))), l_y__2, l_z, 46, l_tl_0_f, this.pen, null);
this.a.btn(l_tl_1_t, (10 + (l_z + 6)), l_y__2, l_z, 46, l_tl_1_f, false, null);
this.a.btn(l_tl_2_t, (10 + (2 * (l_z + 6))), l_y__2, l_z, 46, l_tl_2_f, false, null);
this.a.btn(l_tl_3_t, (10 + (3 * (l_z + 6))), l_y__2, l_z, 46, l_tl_3_f, false, null); } } } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.ch == null)) { return null; }
dynamic l_c = HxMath.floor(((l_x - this.bx) / this.q));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.q));
if (((((l_c >= 0) && (l_r >= 0)) && (l_c < 9)) && (l_r < 9))) { { (this.sel = ((l_r * 9) + l_c));
this.a.sound('tap', 0.4); } } else { (this.sel = (-1)); } }
  dynamic snap() { HxArr.push(this.hist, <String, dynamic>{'v': HxArr.copy(this.val), 'n': HxArr.copy(this.notes)});
if ((this.hist.length > 200)) { HxArr.shift(this.hist); } }
  dynamic input(dynamic l_d) { if (((this.ended == true) || (this.sel < 0))) { { if ((this.sel < 0)) { this.a.say(this.a.T('Tap an empty square first.', null), null); }
return null; } }
if ((hxGet(this.given, this.sel) == true)) { return null; }
this.snap();
if ((this.pen == true)) { { if ((hxGet(this.val, this.sel) == 0)) { (hxSet(this.notes, this.sel, (hxGet(this.notes, this.sel) ^ hxShl(1, l_d)))); }
this.a.sound('tap', null); } } else { { (hxSet(this.val, this.sel, ((hxGet(this.val, this.sel) == l_d) ? 0 : l_d)));
(hxSet(this.notes, this.sel, 0));
if ((hxGet(this.val, this.sel) != 0)) { { { dynamic l_g = 0;
dynamic l_g__1 = hxGet(kg_SudokuMaker.PEER, this.sel);
while ((l_g < l_g__1.length)) { dynamic l_i = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxSet(this.notes, l_i, (hxGet(this.notes, l_i) & (~hxShl(1, l_d))))); } }
if ((l_d != hxGet(hxField(this.ch, 'sol'), this.sel))) { { hxPost(this.miss, this.miss = this.miss + 1);
this.a.sound('miss', null); } } else { { this.a.sound('good', null);
this.units(this.sel); } } } } } }
this.check(); }
  dynamic units(dynamic l_i) { (this.flashed = <dynamic>[]);
{ { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 81)) { dynamic l_j = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxInt((l_j / 9)) == hxInt((l_i / 9)))) { HxArr.push(l_g, l_j); } } }
dynamic l_u = l_g;
dynamic l_all = true;
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_u.length)) { dynamic l_j__1 = hxGet(l_u, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxGet(this.val, l_j__1) != hxGet(hxField(this.ch, 'sol'), l_j__1))) { (l_all = false); } } }
if ((l_all == true)) { { (this.flashed = HxArr.concat(this.flashed, l_u));
(this.flash = 0.9); } } }
{ dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < 81)) { dynamic l_j__2 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
if ((hxMod(l_j__2, 9) == hxMod(l_i, 9))) { HxArr.push(l_g__3, l_j__2); } } }
dynamic l_u__1 = l_g__3;
dynamic l_all__1 = true;
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_u__1.length)) { dynamic l_j__3 = hxGet(l_u__1, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((hxGet(this.val, l_j__3) != hxGet(hxField(this.ch, 'sol'), l_j__3))) { (l_all__1 = false); } } }
if ((l_all__1 == true)) { { (this.flashed = HxArr.concat(this.flashed, l_u__1));
(this.flash = 0.9); } } }
{ dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
while ((l_g__7 < 81)) { dynamic l_j__4 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
if ((((hxInt((hxInt((l_j__4 / 9)) / 3)) * 3) + hxInt((hxMod(l_j__4, 9) / 3))) == ((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3))))) { HxArr.push(l_g__6, l_j__4); } } }
dynamic l_u__2 = l_g__6;
dynamic l_all__2 = true;
{ dynamic l_g__8 = 0;
while ((l_g__8 < l_u__2.length)) { dynamic l_j__5 = hxGet(l_u__2, l_g__8);
(l_g__8 = l_g__8 + 1);
if ((hxGet(this.val, l_j__5) != hxGet(hxField(this.ch, 'sol'), l_j__5))) { (l_all__2 = false); } } }
if ((l_all__2 == true)) { { (this.flashed = HxArr.concat(this.flashed, l_u__2));
(this.flash = 0.9); } } } } }
  dynamic erase() { if ((((this.ended == true) || (this.sel < 0)) || (hxGet(this.given, this.sel) == true))) { return null; }
this.snap();
(hxSet(this.val, this.sel, 0));
(hxSet(this.notes, this.sel, 0));
this.a.sound('tap', null); }
  dynamic undo() { if (((this.ended == true) || (this.hist.length == 0))) { return null; }
dynamic l_x = HxArr.pop(this.hist);
(this.val = hxField(l_x, 'v'));
(this.notes = hxField(l_x, 'n'));
this.a.sound('tap', null); }
  dynamic hint() { if ((this.ended == true)) { return null; }
dynamic l_t = ((((this.sel >= 0) && !(hxGet(this.given, this.sel) == true)) && (hxGet(this.val, this.sel) != hxGet(hxField(this.ch, 'sol'), this.sel))) ? this.sel : (-1));
if ((l_t < 0)) { { dynamic l_g = 0;
while ((l_g < 81)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(this.val, l_i) != hxGet(hxField(this.ch, 'sol'), l_i))) { { (l_t = l_i);
break; } } } } }
if ((l_t < 0)) { return null; }
this.snap();
(hxSet(this.val, l_t, hxGet(hxField(this.ch, 'sol'), l_t)));
(hxSet(this.notes, l_t, 0));
(this.sel = l_t);
hxPost(this.hints, this.hints = this.hints + 1);
if ((this.race != null)) { (this.extra = (this.extra + 30)); }
this.a.sound('good', null);
this.a.say(hxAdd(hxAdd('💡 ', this.a.T('Here is one number to help you.', null)), ((this.race != null) ? ' +30 s' : '')), null);
this.units(l_t);
this.check(); }
  dynamic check() { { dynamic l_g = 0;
while ((l_g < 81)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((hxGet(this.val, l_i) != hxGet(hxField(this.ch, 'sol'), l_i))) { return null; } } }
this.keep(false);
dynamic l_s = this.secs();
this.finish(<String, dynamic>{'ms': hxInt((l_s * 1000)), 'hints': this.hints, 'mistakes': this.miss}, hxAdd(hxAdd(hxAdd(this.a.T('You solved the puzzle!', null), ' '), kg_U.clock(l_s)), ((this.hints > 0) ? hxAdd(hxAdd(hxAdd('\n', this.a.T('Hints used', null)), ': '), this.hints) : '')), ((this.race != null) ? '' : this.bestLine(hxInt(l_s), true, (dynamic l_x) { return kg_U.clock(l_x); }))); }
  dynamic key(dynamic l_k) { if ((this.ch == null)) { return false; }
dynamic l_d = ((l_k.length == 1) ? HxStr.indexOf('123456789', l_k, null) : (-1));
if ((l_d >= 0)) { { this.input((l_d + 1));
return true; } }
if ((l_k == 'Backspace')) { { this.erase();
return true; } }
if ((l_k == 'n')) { { (this.pen = !(this.pen == true));
return true; } }
dynamic l_m = ((l_k == 'ArrowUp') ? (-9) : ((l_k == 'ArrowDown') ? 9 : ((l_k == 'ArrowLeft') ? (-1) : ((l_k == 'ArrowRight') ? 1 : 0))));
if ((l_m != 0)) { { dynamic l_n = (((this.sel < 0) ? 40 : this.sel) + l_m);
if (((l_n >= 0) && (l_n < 81))) { (this.sel = l_n); }
return true; } }
return false; }
  void nw_kg_Sudoku(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Seek extends kg_Puzzle {
  static dynamic COL = <dynamic>[(-801464), (-7614065), (-6631179), (-3557646), (-19846), (-8399159), (-4726657), (-743770), (-5781505), (-11398), (-2506080), (-6298695)];
  dynamic grid;
  dynamic words;
  dynamic n = 8;
  dynamic from;
  dynamic to;
  dynamic first;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic q = 0.0;
  dynamic glow;
  dynamic glowT = 0.0;
  dynamic bad = 0.0;
  dynamic make() { dynamic l_lv = this.a.level;
dynamic l_N = ((l_lv == 'easy') ? 8 : ((l_lv == 'medium') ? 10 : 12));
dynamic l_cnt = ((l_lv == 'easy') ? 6 : ((l_lv == 'medium') ? 8 : 11));
dynamic l_D = <dynamic>[<dynamic>[0, 1], <dynamic>[1, 0]];
if ((l_lv != 'easy')) { (l_D = HxArr.concat(l_D, <dynamic>[<dynamic>[1, 1], <dynamic>[(-1), 1]])); }
if ((l_lv == 'hard')) { (l_D = HxArr.concat(l_D, <dynamic>[<dynamic>[0, (-1)], <dynamic>[(-1), 0], <dynamic>[(-1), (-1)], <dynamic>[1, (-1)]])); }
if ((this.a.rtl == true)) { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_D.length)) { dynamic l_d = hxGet(l_D, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <dynamic>[hxGet(l_d, 0), (-hxGet(l_d, 1))]); } }
(l_D = l_g); } }
dynamic l_best = null;
dynamic l_bn = 0;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_U.shuffle(kg_Bank.themes(this.a));
while ((l_g__2 < l_g__3.length)) { dynamic l_th = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
dynamic l_g__6 = l_N;
while ((l_g__5 < l_g__6)) { dynamic l_r = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
dynamic l_g__9 = l_N;
while ((l_g__8 < l_g__9)) { dynamic l_c = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
HxArr.push(l_g__7, ''); } }
HxArr.push(l_g__4, l_g__7); } }
dynamic l_g__10 = l_g__4;
dynamic l_put = <dynamic>[];
dynamic l_ws = hxField(l_th, 'words');
{ dynamic l_g__11 = 0;
dynamic l_g__12 = kg_U.shuffle(l_ws);
while ((l_g__11 < l_g__12.length)) { dynamic l_w0 = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
if ((l_put.length >= l_cnt)) { break; }
dynamic l_w = HxStringTools.replace(HxStr.toUpperCase(l_w0), ' ', '');
dynamic l_L = kg_U.letters(l_w);
if (((l_L.length > l_N) || (l_L.length < ((this.a.lg == 'zh') ? 2 : 3)))) { continue; }
dynamic l_dup = false;
{ dynamic l_g__13 = 0;
while ((l_g__13 < l_put.length)) { dynamic l_x = hxGet(l_put, l_g__13);
(l_g__13 = l_g__13 + 1);
if (((HxStr.indexOf(hxField(l_x, 'w'), l_w, null) >= 0) || (HxStr.indexOf(l_w, hxField(l_x, 'w'), null) >= 0))) { (l_dup = true); } } }
if ((l_dup == true)) { continue; }
{ dynamic l_g__14 = 0;
while ((l_g__14 < 250)) { dynamic l_t = hxPost(l_g__14, l_g__14 = l_g__14 + 1);
dynamic l_d__1 = kg_U.pick(l_D);
dynamic l_r__1 = kg_U.ri(0, (l_N - 1));
dynamic l_c__1 = kg_U.ri(0, (l_N - 1));
dynamic l_er = (l_r__1 + (hxGet(l_d__1, 0) * (l_L.length - 1)));
dynamic l_ec = (l_c__1 + (hxGet(l_d__1, 1) * (l_L.length - 1)));
if (((((l_er < 0) || (l_ec < 0)) || (l_er >= l_N)) || (l_ec >= l_N))) { continue; }
dynamic l_ok = true;
{ dynamic l_g__15 = 0;
dynamic l_g__16 = l_L.length;
while ((l_g__15 < l_g__16)) { dynamic l_i = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
dynamic l_z = hxGet(hxGet(l_g__10, (l_r__1 + (hxGet(l_d__1, 0) * l_i))), (l_c__1 + (hxGet(l_d__1, 1) * l_i)));
if (((l_z != '') && (l_z != hxGet(l_L, l_i)))) { { (l_ok = false);
break; } } } }
if (!(l_ok == true)) { continue; }
dynamic l_g__17 = <dynamic>[];
{ dynamic l_g__18 = 0;
dynamic l_g__19 = l_L.length;
while ((l_g__18 < l_g__19)) { dynamic l_i__1 = hxPost(l_g__18, l_g__18 = l_g__18 + 1);
HxArr.push(l_g__17, <dynamic>[(l_r__1 + (hxGet(l_d__1, 0) * l_i__1)), (l_c__1 + (hxGet(l_d__1, 1) * l_i__1))]); } }
dynamic l_cells = l_g__17;
{ dynamic l_g__20 = 0;
dynamic l_g__21 = l_L.length;
while ((l_g__20 < l_g__21)) { dynamic l_i__2 = hxPost(l_g__20, l_g__20 = l_g__20 + 1);
(hxSet(hxGet(l_g__10, hxGet(hxGet(l_cells, l_i__2), 0)), hxGet(hxGet(l_cells, l_i__2), 1), hxGet(l_L, l_i__2))); } }
HxArr.push(l_put, <String, dynamic>{'w': l_w, 'cells': l_cells});
break; } } } }
if ((l_put.length > l_bn)) { { dynamic l_fill = <dynamic>[];
{ dynamic l_g__22 = 0;
while ((l_g__22 < l_put.length)) { dynamic l_x__1 = hxGet(l_put, l_g__22);
(l_g__22 = l_g__22 + 1);
{ dynamic l_g__23 = 0;
dynamic l_g__24 = kg_U.letters(hxField(l_x__1, 'w'));
while ((l_g__23 < l_g__24.length)) { dynamic l_l = hxGet(l_g__24, l_g__23);
(l_g__23 = l_g__23 + 1);
HxArr.push(l_fill, l_l); } } } }
{ dynamic l_g__25 = 0;
dynamic l_g__26 = l_N;
while ((l_g__25 < l_g__26)) { dynamic l_r__2 = hxPost(l_g__25, l_g__25 = l_g__25 + 1);
{ dynamic l_g__27 = 0;
dynamic l_g__28 = l_N;
while ((l_g__27 < l_g__28)) { dynamic l_c__2 = hxPost(l_g__27, l_g__27 = l_g__27 + 1);
if ((hxGet(hxGet(l_g__10, l_r__2), l_c__2) == '')) { (hxSet(hxGet(l_g__10, l_r__2), l_c__2, kg_U.pick(l_fill))); } } } } }
(l_bn = l_put.length);
(l_best = <String, dynamic>{'grid': l_g__10, 'words': l_put, 'theme': hxField(l_th, 'theme')}); } }
if ((l_bn >= l_cnt)) { break; } } }
return l_best; }
  dynamic ready() { (this.grid = hxField(this.ch, 'grid'));
(this.n = this.grid.length);
dynamic l_w = hxField(this.ch, 'words');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_w.length)) { dynamic l_x = hxGet(l_w, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'w': hxField(l_x, 'w'), 'cells': hxField(l_x, 'cells'), 'found': false}); } }
(this.words = l_g); }
  dynamic help() { return this.a.T('Drag across a word, or tap its first and last letter.', null); }
  dynamic step(dynamic l_dt) { if (((this.glowT > 0) || (this.bad > 0))) { { (this.glowT = (this.glowT - l_dt));
(this.bad = (this.bad - l_dt));
super.step(l_dt);
return true; } }
return super.step(l_dt); }
  dynamic line(dynamic l_x, dynamic l_y) { dynamic l_dr = (hxGet(l_y, 0) - hxGet(l_x, 0));
dynamic l_dc = (hxGet(l_y, 1) - hxGet(l_x, 1));
dynamic l_l = kg_U.clampI(((l_dr < 0) ? (-l_dr) : l_dr), 0, 99);
dynamic l_m = ((l_dc < 0) ? (-l_dc) : l_dc);
if ((l_m > l_l)) { (l_l = l_m); }
if ((l_l == 0)) { return <dynamic>[l_x]; }
if ((((l_dr != 0) && (l_dc != 0)) && (((l_dr < 0) ? (-l_dr) : l_dr) != l_m))) { return null; }
dynamic l_sr = hxInt((l_dr / l_l));
dynamic l_sc = hxInt((l_dc / l_l));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = (l_l + 1);
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <dynamic>[(hxGet(l_x, 0) + (l_sr * l_i)), (hxGet(l_x, 1) + (l_sc * l_i))]); } }
return l_g; }
  dynamic pill(dynamic l_l, dynamic l_c) { dynamic l_s = hxGet(l_l, 0);
dynamic l_e = hxGet(l_l, (l_l.length - 1));
this.a.seg((this.bx + ((hxGet(l_s, 1) + 0.5) * this.q)), (this.by + ((hxGet(l_s, 0) + 0.5) * this.q)), ((this.bx + ((hxGet(l_e, 1) + 0.5) * this.q)) + 0.01), (this.by + ((hxGet(l_e, 0) + 0.5) * this.q)), l_c, (this.q * 0.78)); }
  dynamic draw(dynamic l_w, dynamic l_h) { this.veil(l_w, l_h, (-12617117), (-15254992));
dynamic l_tp = this.head(hxAdd(hxAdd(hxAdd(((hxField(this.ch, 'theme') == null) ? '' : hxAdd(this.a.T(hxField(this.ch, 'theme'), null), ' · ')), this.count()), ' / '), this.words.length), l_w, null);
dynamic l_wide = (l_w > l_h);
dynamic l_side = ((l_wide == true) ? kg_U.max(180, (l_w * 0.28)) : 0.0);
dynamic l_rows = HxMath.ceil((this.words.length / 3));
dynamic l_S = kg_U.min(((l_w - l_side) - 20), (((l_h - l_tp) - this.a.bottom) - ((l_wide == true) ? 12 : ((l_rows * 32) + 74))));
(this.q = (l_S / this.n));
(this.bx = ((l_wide == true) ? (((l_w - l_side) - l_S) / 2) : ((l_w - l_S) / 2)));
(this.by = (l_tp + 4));
this.a.box((this.bx - 6), (this.by - 2), (l_S + 12), (l_S + 12), 16, 1426063360);
this.a.box((this.bx - 6), (this.by - 6), (l_S + 12), (l_S + 12), 16, (-1817));
{ dynamic l_g = 0;
dynamic l_g__1 = this.words.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((hxField(hxGet(this.words, l_i), 'found') == true)) { this.pill(hxField(hxGet(this.words, l_i), 'cells'), hxGet(kg_Seek.COL, hxMod(l_i, 12))); } } }
if (((this.from != null) && (this.to != null))) { { dynamic l_l = this.line(this.from, this.to);
if ((l_l != null)) { this.pill(l_l, (-1434755417)); } } }
if ((this.first != null)) { this.a.disc((this.bx + ((hxGet(this.first, 1) + 0.5) * this.q)), (this.by + ((hxGet(this.first, 0) + 0.5) * this.q)), (this.q * 0.42), (-1434755417)); }
if (((this.glowT > 0) && (hxMod(hxInt((this.glowT * 5)), 2) == 0))) { this.a.disc((this.bx + ((hxGet(this.glow, 1) + 0.5) * this.q)), (this.by + ((hxGet(this.glow, 0) + 0.5) * this.q)), (this.q * 0.45), (-868018)); }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.n;
while ((l_g__2 < l_g__3)) { dynamic l_r = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.n;
while ((l_g__4 < l_g__5)) { dynamic l_c = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
this.a.txt(hxGet(hxGet(this.grid, l_r), l_c), (this.bx + ((l_c + 0.5) * this.q)), (this.by + ((l_r + 0.5) * this.q)), (this.q * ((this.a.lg == 'zh') ? 0.62 : 0.52)), (-14016707), true, 0, (this.q * 0.92)); } } } }
dynamic l_x0 = ((l_wide == true) ? (l_w - l_side) : 10.0);
dynamic l_y = ((l_wide == true) ? (l_tp + 4) : ((this.by + l_S) + 18));
dynamic l_cols = ((l_wide == true) ? 1 : 3);
dynamic l_cw = ((((l_wide == true) ? (l_side - 10) : (l_w - 20)) - ((l_cols - 1) * 6)) / l_cols);
dynamic l_rh = ((l_wide == true) ? kg_U.min(32, ((((l_h - l_y) - 60) - this.a.bottom) / this.words.length)) : 30.0);
{ dynamic l_g__6 = 0;
dynamic l_g__7 = this.words.length;
while ((l_g__6 < l_g__7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_k = hxMod(l_i__1, l_cols);
if ((this.a.rtl == true)) { (l_k = ((l_cols - 1) - l_k)); }
dynamic l_x = (l_x0 + (l_k * (l_cw + 6)));
dynamic l_yy = (l_y + (hxInt((l_i__1 / l_cols)) * (l_rh + 2)));
dynamic l_f = hxField(hxGet(this.words, l_i__1), 'found');
this.a.box(l_x, l_yy, l_cw, (l_rh - 2), 9, ((l_f == true) ? hxGet(kg_Seek.COL, hxMod(l_i__1, 12)) : 872415231));
this.a.txt(hxAdd(((l_f == true) ? '✓ ' : ''), hxField(hxGet(this.words, l_i__1), 'w')), (l_x + (l_cw / 2)), ((l_yy + (l_rh / 2)) - 1), kg_U.min(14, (l_rh * 0.5)), ((l_f == true) ? (-14016707) : (-1)), true, 0, (l_cw - 8)); } }
(l_y = (l_y + ((HxMath.ceil((this.words.length / l_cols)) * (l_rh + 2)) + 8)));
if ((this.race == null)) { { dynamic l_tmp = this.a;
dynamic l_tmp__1 = hxAdd('💡 ', this.a.T('Hint', null));
dynamic l_tmp__2 = kg_U.min(l_y, ((l_h - this.a.bottom) - 50));
l_tmp.btn(l_tmp__1, ((l_wide == true) ? l_x0 : ((l_w / 2) - 70)), l_tmp__2, ((l_wide == true) ? (l_side - 10) : 140), 42, this.hint, false, null); } } }
  dynamic count() { dynamic l_c = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = this.words;
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxField(l_x, 'found') == true)) { (l_c = l_c + 1); } } }
return l_c; }
  dynamic cell(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / this.q));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.q));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= this.n)) || (l_r >= this.n))) { return null; } else { return <dynamic>[l_r, l_c]; } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
(this.from = this.cell(l_x, l_y));
(this.to = this.from); }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.from == null)) { return null; }
dynamic l_c = this.cell(l_x, l_y);
if (((l_c != null) && ((hxGet(l_c, 0) != hxGet(this.to, 0)) || (hxGet(l_c, 1) != hxGet(this.to, 1))))) { { if ((this.line(this.from, l_c) != null)) { { (this.to = l_c);
this.a.sound('step', 0.4); } } } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.from == null)) { return null; }
dynamic l_s = this.from;
dynamic l_e = this.to;
(this.from = null);
(this.to = null);
if (((hxGet(l_s, 0) == hxGet(l_e, 0)) && (hxGet(l_s, 1) == hxGet(l_e, 1)))) { { if (((this.first != null) && ((hxGet(this.first, 0) != hxGet(l_s, 0)) || (hxGet(this.first, 1) != hxGet(l_s, 1))))) { { this.test(this.line(this.first, l_s));
(this.first = null); } } else { { (this.first = ((this.first == null) ? l_s : null));
this.a.sound('tap', null); } } } } else { { (this.first = null);
this.test(this.line(l_s, l_e)); } } }
  dynamic test(dynamic l_l) { if (((l_l == null) || (l_l.length < 2))) { return null; }
dynamic l_s = hxGet(l_l, 0);
dynamic l_e = hxGet(l_l, (l_l.length - 1));
{ dynamic l_g = 0;
dynamic l_g__1 = this.words;
while ((l_g < l_g__1.length)) { dynamic l_w = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((!(hxField(l_w, 'found') == true) && (hxField(l_w, 'cells').length == l_l.length))) { { dynamic l_p0 = hxGet(hxField(l_w, 'cells'), 0);
dynamic l_p1 = hxGet(hxField(l_w, 'cells'), (l_l.length - 1));
dynamic l_same; l_same = (dynamic l_u, dynamic l_v) { if ((hxGet(l_u, 0) == hxGet(l_v, 0))) { return (hxGet(l_u, 1) == hxGet(l_v, 1)); } else { return false; } };
if ((((l_same(l_s, l_p0) == true) && (l_same(l_e, l_p1) == true)) || ((l_same(l_s, l_p1) == true) && (l_same(l_e, l_p0) == true)))) { { (hxPut(l_w, 'found', true));
this.a.sound('good', null);
if ((this.count() == this.words.length)) { { dynamic l_t = this.secs();
this.finish(<String, dynamic>{'ms': hxInt((l_t * 1000)), 'found': this.words.length}, hxAdd(hxAdd(this.a.T('You found all {0} words!', <dynamic>[this.words.length]), ' '), kg_U.clock(l_t)), ((this.race != null) ? '' : this.bestLine(hxInt(l_t), true, (dynamic l_x) { return kg_U.clock(l_x); }))); } }
return null; } } } } } }
this.a.sound('miss', 0.6); }
  dynamic hint() { dynamic l_g = 0;
dynamic l_g__1 = this.words;
while ((l_g < l_g__1.length)) { dynamic l_w = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (!(hxField(l_w, 'found') == true)) { { (this.glow = hxGet(hxField(l_w, 'cells'), 0));
(this.glowT = 2);
this.a.say(this.a.T('Look for {0}. It starts at the flashing letter.', <dynamic>[hxField(l_w, 'w')]), null);
return null; } } } }
  void nw_kg_Seek(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Cross extends kg_Puzzle {
  static dynamic K = 100;
  static dynamic plan(dynamic l_a) { dynamic l_ex = kg_Bank.extra(l_a);
dynamic l_lo = kg_Bank.local(l_a);
dynamic l_cl = HxStringMap();
dynamic l_hc = HxStringMap();
dynamic l_take; l_take = (dynamic l_src, dynamic l_to) { dynamic l_g = 0;
dynamic l_g__1 = HxReflect.fields(l_src);
while ((l_g < l_g__1.length)) { dynamic l_k = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_w = ((l_lo == null) ? l_k : ((hxField(l_lo, 'answers') == null) ? null : HxReflect.field(hxField(l_lo, 'answers'), l_k)));
if (((l_w != null) && (kg_U.letters(l_w).length >= 2))) { { dynamic l_v = l_a.T(HxReflect.field(l_src, l_k), null);
l_to.set(l_w, l_v); } } } };
l_take(hxField(l_ex, 'clues'), l_cl);
l_take(hxField(l_ex, 'hardclues'), l_hc);
dynamic l_hard = (l_a.level == 'hard');
dynamic l_want = ((l_a.level == 'easy') ? 6 : ((l_hard == true) ? 14 : 9));
dynamic l_N = ((l_hard == true) ? 15 : 13);
dynamic l_ws;
if ((l_hard == true)) { { dynamic l_g__2 = <dynamic>[];
{ dynamic l_k__1 = l_hc.keys();
while ((hxField(l_k__1, 'hasNext')() == true)) { dynamic l_k__2 = hxField(l_k__1, 'next')();
HxArr.push(l_g__2, l_k__2); } }
dynamic l_ws__1 = kg_U.shuffle(l_g__2);
dynamic l_g__3 = <dynamic>[];
{ dynamic l_k__3 = l_cl.keys();
while ((hxField(l_k__3, 'hasNext')() == true)) { dynamic l_k__4 = hxField(l_k__3, 'next')();
dynamic l_ws__2 = ((l_a.lg == 'zh') ? 3 : 6);
if ((kg_U.letters(l_k__4).length >= l_ws__2)) { HxArr.push(l_g__3, l_k__4); } } }
(l_ws = HxArr.concat(l_ws__1, kg_U.shuffle(l_g__3)));
{ dynamic l_k__5 = l_hc.keys();
while ((hxField(l_k__5, 'hasNext')() == true)) { dynamic l_k__6 = hxField(l_k__5, 'next')();
{ dynamic l_v__1 = l_hc.get(l_k__6);
l_cl.set(l_k__6, l_v__1); } } } } } else { { dynamic l_g__4 = <dynamic>[];
{ dynamic l_k__7 = l_cl.keys();
while ((hxField(l_k__7, 'hasNext')() == true)) { dynamic l_k__8 = hxField(l_k__7, 'next')();
dynamic l_ws__3 = ((l_a.level == 'easy') ? 7 : 10);
if ((kg_U.letters(l_k__8).length <= l_ws__3)) { HxArr.push(l_g__4, l_k__8); } } }
(l_ws = kg_U.shuffle(l_g__4)); } }
dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_ws.length)) { dynamic l_w__1 = hxGet(l_ws, l_g__6);
(l_g__6 = l_g__6 + 1);
if (((kg_U.letters(l_w__1).length <= (l_N - 1)) && (HxStr.indexOf(l_w__1, ' ', null) < 0))) { HxArr.push(l_g__5, l_w__1); } } }
(l_ws = l_g__5);
dynamic l_best = <dynamic>[];
dynamic l_tries = ((l_lo != null) ? 14 : 6);
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_tries;
while ((l_g__7 < l_g__8)) { dynamic l_t = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_g__9 = <dynamic>[];
{ dynamic l_g__10 = 0;
dynamic l_g__11 = l_N;
while ((l_g__10 < l_g__11)) { dynamic l_r = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
dynamic l_g__12 = <dynamic>[];
{ dynamic l_g__13 = 0;
dynamic l_g__14 = l_N;
while ((l_g__13 < l_g__14)) { dynamic l_c = hxPost(l_g__13, l_g__13 = l_g__13 + 1);
HxArr.push(l_g__12, ''); } }
HxArr.push(l_g__9, l_g__12); } }
dynamic l_g__15 = l_g__9;
dynamic l_g__16 = <dynamic>[];
{ dynamic l_g__17 = 0;
dynamic l_g__18 = l_N;
while ((l_g__17 < l_g__18)) { dynamic l_r__1 = hxPost(l_g__17, l_g__17 = l_g__17 + 1);
dynamic l_g__19 = <dynamic>[];
{ dynamic l_g__20 = 0;
dynamic l_g__21 = l_N;
while ((l_g__20 < l_g__21)) { dynamic l_c__1 = hxPost(l_g__20, l_g__20 = l_g__20 + 1);
HxArr.push(l_g__19, 0); } }
HxArr.push(l_g__16, l_g__19); } }
dynamic l_dirs = l_g__16;
dynamic l_put = <dynamic>[];
dynamic l_fits; l_fits = (dynamic l_L, dynamic l_r__2, dynamic l_c__2, dynamic l_dr, dynamic l_dc) { dynamic l_n = l_L.length;
dynamic l_x = 0;
dynamic l_er = (l_r__2 + (l_dr * (l_n - 1)));
dynamic l_ec = (l_c__2 + (l_dc * (l_n - 1)));
if (((((l_r__2 < 0) || (l_c__2 < 0)) || (l_er >= l_N)) || (l_ec >= l_N))) { return (-1); }
if (((((l_r__2 - l_dr) >= 0) && ((l_c__2 - l_dc) >= 0)) && (hxGet(hxGet(l_g__15, (l_r__2 - l_dr)), (l_c__2 - l_dc)) != ''))) { return (-1); }
if (((((l_er + l_dr) < l_N) && ((l_ec + l_dc) < l_N)) && (hxGet(hxGet(l_g__15, (l_er + l_dr)), (l_ec + l_dc)) != ''))) { return (-1); }
{ dynamic l_g__22 = 0;
dynamic l_g__23 = l_n;
while ((l_g__22 < l_g__23)) { dynamic l_i = hxPost(l_g__22, l_g__22 = l_g__22 + 1);
dynamic l_y = (l_r__2 + (l_dr * l_i));
dynamic l_z = (l_c__2 + (l_dc * l_i));
dynamic l_h = hxGet(hxGet(l_g__15, l_y), l_z);
if ((l_h != '')) { { if (((l_h != hxGet(l_L, l_i)) || ((hxGet(hxGet(l_dirs, l_y), l_z) & ((l_dr == 1) ? 2 : 1)) != 0))) { return (-1); }
(l_x = l_x + 1); } } else { if ((((l_dr == 0) ? (((l_y > 0) && (hxGet(hxGet(l_g__15, (l_y - 1)), l_z) != '')) || ((l_y < (l_N - 1)) && (hxGet(hxGet(l_g__15, (l_y + 1)), l_z) != ''))) : (((l_z > 0) && (hxGet(hxGet(l_g__15, l_y), (l_z - 1)) != '')) || ((l_z < (l_N - 1)) && (hxGet(hxGet(l_g__15, l_y), (l_z + 1)) != '')))) == true)) { return (-1); } } } }
return l_x; };
dynamic l_add; l_add = (dynamic l_w__2, dynamic l_L__1, dynamic l_r__3, dynamic l_c__3, dynamic l_dr__1, dynamic l_dc__1) { { dynamic l_g__24 = 0;
dynamic l_g__25 = l_L__1.length;
while ((l_g__24 < l_g__25)) { dynamic l_i__1 = hxPost(l_g__24, l_g__24 = l_g__24 + 1);
(hxSet(hxGet(l_g__15, (l_r__3 + (l_dr__1 * l_i__1))), (l_c__3 + (l_dc__1 * l_i__1)), hxGet(l_L__1, l_i__1)));
(() { final t_2 = hxGet(l_dirs, (l_r__3 + (l_dr__1 * l_i__1))); final u_t_2 = (l_c__3 + (l_dc__1 * l_i__1)); final o_t_2 = hxGet(t_2, u_t_2); final n_t_2 = (o_t_2 | ((l_dr__1 == 1) ? 2 : 1)); hxSet(t_2, u_t_2, n_t_2); return n_t_2; })(); } }
HxArr.push(l_put, <String, dynamic>{'w': l_w__2, 'r': l_r__3, 'c': l_c__3, 'dr': l_dr__1, 'dc': l_dc__1, 'q': l_cl.get(l_w__2)}); };
if ((l_t > 0)) { (l_ws = kg_U.shuffle(l_ws)); }
dynamic l_F = kg_U.letters(hxGet(l_ws, 0));
l_add(hxGet(l_ws, 0), l_F, hxInt((l_N / 2)), hxInt(((l_N - l_F.length) / 2)), 0, 1);
{ dynamic l_g__26 = 1;
dynamic l_g__27 = l_ws.length;
while ((l_g__26 < l_g__27)) { dynamic l_k__9 = hxPost(l_g__26, l_g__26 = l_g__26 + 1);
if ((l_put.length >= l_want)) { break; }
dynamic l_L__2 = kg_U.letters(hxGet(l_ws, l_k__9));
dynamic l_bf = 0;
dynamic l_b = null;
{ dynamic l_g__28 = 0;
while ((l_g__28 < l_put.length)) { dynamic l_p = hxGet(l_put, l_g__28);
(l_g__28 = l_g__28 + 1);
dynamic l_P = kg_U.letters(hxField(l_p, 'w'));
{ dynamic l_g__29 = 0;
dynamic l_g__30 = l_P.length;
while ((l_g__29 < l_g__30)) { dynamic l_i__2 = hxPost(l_g__29, l_g__29 = l_g__29 + 1);
{ dynamic l_g__31 = 0;
dynamic l_g__32 = l_L__2.length;
while ((l_g__31 < l_g__32)) { dynamic l_j = hxPost(l_g__31, l_g__31 = l_g__31 + 1);
if ((hxGet(l_P, l_i__2) == hxGet(l_L__2, l_j))) { { dynamic l_dr__2 = (1 - hxField(l_p, 'dr'));
dynamic l_dc__2 = (1 - hxField(l_p, 'dc'));
dynamic l_r__4 = ((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i__2)) - (l_dr__2 * l_j));
dynamic l_c__4 = ((hxField(l_p, 'c') + (hxField(l_p, 'dc') * l_i__2)) - (l_dc__2 * l_j));
dynamic l_f = l_fits(l_L__2, l_r__4, l_c__4, l_dr__2, l_dc__2);
if (((l_f > l_bf) || (((l_f == l_bf) && (l_f > 0)) && (kg_U.rnd() < 0.3)))) { { (l_bf = l_f);
(l_b = <dynamic>[l_r__4, l_c__4, l_dr__2, l_dc__2]); } } } } } } } } } }
if ((l_b != null)) { l_add(hxGet(l_ws, l_k__9), l_L__2, hxGet(l_b, 0), hxGet(l_b, 1), hxGet(l_b, 2), hxGet(l_b, 3)); } } }
if ((l_put.length > l_best.length)) { (l_best = l_put); }
if ((l_best.length >= l_want)) { break; } } }
return <String, dynamic>{'N': l_N, 'hard': l_hard, 'p': l_best}; }
  dynamic ps;
  dynamic at = HxIntMap();
  dynamic val = HxIntMap();
  dynamic shown = HxIntMap();
  dynamic mark = HxIntMap();
  dynamic r0 = 0;
  dynamic c0 = 0;
  dynamic rows = 1;
  dynamic cols = 1;
  dynamic cur;
  dynamic ci = 0;
  dynamic hints = 0;
  dynamic used = 0;
  dynamic lost = 0;
  dynamic keys;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic q = 0.0;
  dynamic gone = HxStringMap();
  dynamic make() { return kg_Cross.plan(this.a); }
  dynamic ready() { dynamic l_gthis = this;
dynamic l_l = hxField(this.ch, 'p');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_x = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'w': hxField(l_x, 'w'), 'r': hxField(l_x, 'r'), 'c': hxField(l_x, 'c'), 'dr': hxField(l_x, 'dr'), 'dc': hxField(l_x, 'dc'), 'q': hxField(l_x, 'q'), 'n': 0}); } }
(this.ps = l_g);
(this.r0 = 99);
(this.c0 = 99);
dynamic l_r1 = 0;
dynamic l_c1 = 0;
dynamic l_set = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.ps;
while ((l_g__2 < l_g__3.length)) { dynamic l_p = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_L = kg_U.letters(hxField(l_p, 'w'));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_L.length;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_r = (hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i));
dynamic l_c = (hxField(l_p, 'c') + (hxField(l_p, 'dc') * l_i));
{ dynamic l_v = hxGet(l_L, l_i);
this.at.set(((l_r * 100) + l_c), l_v); }
if ((l_r < this.r0)) { (this.r0 = l_r); }
if ((l_c < this.c0)) { (this.c0 = l_c); }
if ((l_r > l_r1)) { (l_r1 = l_r); }
if ((l_c > l_c1)) { (l_c1 = l_c); }
if ((HxArr.indexOf(l_set, hxGet(l_L, l_i), null) < 0)) { HxArr.push(l_set, hxGet(l_L, l_i)); } } }
this.gone.set(hxField(l_p, 'w'), 0); } }
(this.rows = ((l_r1 - this.r0) + 1));
(this.cols = ((l_c1 - this.c0) + 1));
dynamic l_o = HxArr.copy(this.ps);
HxArr.sort(l_o, (dynamic l_x__1, dynamic l_y) { if ((hxField(l_x__1, 'r') != hxField(l_y, 'r'))) { return (hxField(l_x__1, 'r') - hxField(l_y, 'r')); } else { if ((l_gthis.a.rtl == true)) { return (hxField(l_y, 'c') - hxField(l_x__1, 'c')); } else { return (hxField(l_x__1, 'c') - hxField(l_y, 'c')); } } });
dynamic l_n = 0;
dynamic l_st = HxIntMap();
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_o.length)) { dynamic l_p__1 = hxGet(l_o, l_g__6);
(l_g__6 = l_g__6 + 1);
dynamic l_k = ((hxField(l_p__1, 'r') * 100) + hxField(l_p__1, 'c'));
if (!(l_st.exists(l_k) == true)) { { dynamic l_v__1 = (l_n = l_n + 1);
l_st.set(l_k, l_v__1); } }
(hxPut(l_p__1, 'n', l_st.get(l_k))); } }
(this.ps = l_o);
(this.cur = hxGet(this.ps, 0));
dynamic l_latin = true;
{ dynamic l_g__7 = 0;
while ((l_g__7 < l_set.length)) { dynamic l_x__2 = hxGet(l_set, l_g__7);
(l_g__7 = l_g__7 + 1);
if ((((l_x__2.length > 1) || (l_x__2.compareTo('A') < 0)) || (l_x__2.compareTo('Z') > 0))) { (l_latin = false); } } }
if ((l_latin == true)) { (this.keys = HxStr.split('QWERTYUIOPASDFGHJKLZXCVBNM', '')); } else { { (this.keys = l_set);
HxArr.sort(this.keys, (dynamic l_x__3, dynamic l_y__1) { if ((l_x__3.compareTo(l_y__1) < 0)) { return (-1); } else { if ((l_x__3.compareTo(l_y__1) > 0)) { return 1; } else { return 0; } } }); } }
(this.hints = ((this.race != null) ? 5 : ((this.a.level == 'easy') ? 6 : ((this.a.level == 'medium') ? 4 : 0)))); }
  dynamic kx(dynamic l_p, dynamic l_i) { return ((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)); }
  dynamic len(dynamic l_p) { return kg_U.letters(hxField(l_p, 'w')).length; }
  dynamic solved(dynamic l_p) { { dynamic l_g = 0;
dynamic l_g__1 = this.len(l_p);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((this.val.get(((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i))) != this.at.get(((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i))))) { return false; } } }
return true; }
  dynamic points() { dynamic l_s = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = this.ps;
while ((l_g < l_g__1.length)) { dynamic l_p = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_s = (l_s + kg_U.clampI((10 - this.gone.get(hxField(l_p, 'w'))), 0, 10))); } }
return l_s; }
  dynamic help() { return this.a.T(((this.race != null) ? 'The fastest wins. A revealed letter adds 20 seconds.' : 'Every word is worth 10 points. A revealed letter costs 2 points, and a revealed word gives no points.'), null); }
  dynamic menu() { dynamic l_gthis = this;
dynamic l_o = <dynamic>[];
if ((this.race == null)) { HxArr.push(l_o, <String, dynamic>{'t': hxAdd('🔎 ', this.a.T('Reveal the word', null)), 'f': () { l_gthis.a.shut();
if ((l_gthis.solved(l_gthis.cur) == true)) { return null; }
{ dynamic l_g = 0;
dynamic l_g__1 = l_gthis.len(l_gthis.cur);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = l_gthis.cur;
dynamic l_k = ((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i));
if ((l_gthis.val.get(l_k) != l_gthis.at.get(l_k))) { { { dynamic l_this_ = l_gthis.val;
dynamic l_v = l_gthis.at.get(l_k);
l_this_.set(l_k, l_v); }
l_gthis.shown.set(l_k, true); } } } }
l_gthis.gone.set(hxField(l_gthis.cur, 'w'), 10);
l_gthis.check(); }}); }
HxArr.push(l_o, <String, dynamic>{'t': hxAdd('✔ ', this.a.T('Check my answers', null)), 'f': () { l_gthis.a.shut();
(l_gthis.mark = HxIntMap());
dynamic l_b = false;
{ dynamic l_k__1 = l_gthis.val.keys();
while ((hxField(l_k__1, 'hasNext')() == true)) { dynamic l_k__2 = hxField(l_k__1, 'next')();
if (((l_gthis.val.get(l_k__2) != '') && (l_gthis.val.get(l_k__2) != l_gthis.at.get(l_k__2)))) { { l_gthis.mark.set(l_k__2, true);
(l_b = true); } } } }
l_gthis.a.sound(((l_b == true) ? 'miss' : 'good'), null); }});
return l_o; }
  dynamic colOf(dynamic l_c) { if ((this.a.rtl == true)) { return (this.bx + (((this.cols - 1) - (l_c - this.c0)) * this.q)); } else { return (this.bx + ((l_c - this.c0) * this.q)); } }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-8760784), (-13755376));
dynamic l_tp = this.head(((this.race == null) ? hxAdd(hxAdd(hxAdd('⭐ ', this.points()), ' / '), (this.ps.length * 10)) : hxAdd(hxAdd(this.ps.length, ' '), this.a.T('words', null))), l_w, null);
dynamic l_wide = (l_w > l_h);
dynamic l_kw = ((l_wide == true) ? (l_w * 0.46) : l_w);
dynamic l_per; if ((this.keys.length > 20)) { { 
l_per = ((l_wide == true) ? 9 : 10); } } else { l_per = ((this.keys.length > 12) ? 8 : 6); }
dynamic l_kr = HxMath.ceil((this.keys.length / l_per));
dynamic l_kh = ((l_wide == true) ? kg_U.min(44, (((l_h - l_tp) - 120) / l_kr)) : kg_U.min(46, ((l_h * 0.32) / l_kr)));
dynamic l_low = ((l_kr * (l_kh + 5)) + 54);
dynamic l_aw = ((l_wide == true) ? ((l_w - l_kw) - 16) : (l_w - 12));
dynamic l_ah = (((l_h - l_tp) - this.a.bottom) - ((l_wide == true) ? 10 : (l_low + 84)));
(this.q = kg_U.min(kg_U.min((l_aw / this.cols), (l_ah / this.rows)), 52));
(this.bx = (((l_wide == true) ? 6 : 0) + ((((l_wide == true) ? (l_aw + 6) : l_w) - (this.q * this.cols)) / 2)));
(this.by = (l_tp + kg_U.max(0, ((l_ah - (this.q * this.rows)) / 2))));
{ dynamic l_k = this.at.keys();
while ((hxField(l_k, 'hasNext')() == true)) { dynamic l_k__1 = hxField(l_k, 'next')();
dynamic l_r = hxInt((l_k__1 / 100));
dynamic l_c = hxMod(l_k__1, 100);
dynamic l_x = this.colOf(l_c);
dynamic l_y = (this.by + ((l_r - this.r0) * this.q));
dynamic l_on = false;
dynamic l_here = false;
{ dynamic l_g = 0;
dynamic l_g__1 = this.len(this.cur);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = this.cur;
if ((((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)) == l_k__1)) { { (l_on = true);
(l_here = (l_i == this.ci)); } } } }
dynamic l_ok = (((this.val.get(l_k__1) != null) && (this.val.get(l_k__1) == this.at.get(l_k__1))) && (this.wordDone(l_k__1) == true));
this.a.box((l_x + 1), (l_y + 1), (this.q - 2), (this.q - 2), 5, ((this.mark.exists(l_k__1) == true) ? (-608084) : ((l_here == true) ? (-9360) : ((l_on == true) ? (-3644) : ((this.shown.exists(l_k__1) == true) ? (-2501914) : ((l_ok == true) ? (-3281973) : (-1)))))));
if (((this.val.get(l_k__1) != null) && (this.val.get(l_k__1) != ''))) { this.a.txt(this.val.get(l_k__1), (l_x + (this.q / 2)), (l_y + (this.q * 0.55)), (this.q * 0.56), (-14016707), true, 0, (this.q * 0.86)); } } }
dynamic l_dn = HxIntMap();
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.ps;
while ((l_g__2 < l_g__3.length)) { dynamic l_p__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_k__2 = ((hxField(l_p__1, 'r') * 100) + hxField(l_p__1, 'c'));
if (!(l_dn.exists(l_k__2) == true)) { { l_dn.set(l_k__2, true);
this.a.txt(hxAdd('', hxField(l_p__1, 'n')), (this.colOf(hxField(l_p__1, 'c')) + ((this.a.rtl == true) ? (this.q - 4) : 4)), ((this.by + ((hxField(l_p__1, 'r') - this.r0) * this.q)) + (this.q * 0.2)), kg_U.max(8, (this.q * 0.24)), (-7710166), true, ((this.a.rtl == true) ? 1 : (-1)), null); } } } }
dynamic l_kx0 = ((l_wide == true) ? (l_w - l_kw) : 0.0);
dynamic l_y__1 = ((l_wide == true) ? (l_tp + 4) : (((l_h - this.a.bottom) - l_low) - 78));
this.a.box((l_kx0 + 8), l_y__1, (l_kw - 16), 70, 14, (-1817));
dynamic l_cw = (l_kw - 110);
dynamic l_cs = hxAdd(hxAdd(hxAdd(hxField(this.cur, 'n'), ((hxField(this.cur, 'dr') == 1) ? ' ↓ ' : ((this.a.rtl == true) ? ' ← ' : ' → '))), hxField(this.cur, 'q')), ((hxField(this.ch, 'hard') == true) ? '' : hxAdd(hxAdd(' (', this.len(this.cur)), ')')));
dynamic l_cz = 16.0;
while (((l_cz > 10) && (this.p.para(l_cs, 0, 0, l_cw, l_cz, (-14016707), true, 0, false) > 64))) { (l_cz = l_cz - 1); }
dynamic l_ph = this.p.para(l_cs, 0, 0, l_cw, l_cz, (-14016707), true, 0, false);
this.p.para(l_cs, (l_kx0 + 55), ((l_y__1 + 35) - (l_ph / 2)), l_cw, l_cz, (-14016707), true, 0, true);
this.a.btn('‹', (l_kx0 + 12), (l_y__1 + 12), 38, 46, () { l_gthis.go(((l_gthis.a.rtl == true) ? 1 : (-1))); }, false, null);
this.a.btn('›', ((l_kx0 + l_kw) - 50), (l_y__1 + 12), 38, 46, () { l_gthis.go(((l_gthis.a.rtl == true) ? (-1) : 1)); }, false, null);
(l_y__1 = (l_y__1 + 78));
dynamic l_u = (((l_kw - 16) - ((l_per - 1) * 4)) / l_per);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.keys.length;
while ((l_g__4 < l_g__5)) { dynamic l_i__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_k__3 = hxMod(l_i__1, l_per);
dynamic l_rr = hxInt((l_i__1 / l_per));
if ((this.a.rtl == true)) { (l_k__3 = ((l_per - 1) - l_k__3)); }
dynamic l_l = hxGet(this.keys, l_i__1);
dynamic l_x__1 = ((l_kx0 + 8) + (l_k__3 * (l_u + 4)));
dynamic l_yy = (l_y__1 + (l_rr * (l_kh + 5)));
dynamic l_d = this.a.pressed(l_x__1, l_yy, l_u, l_kh);
this.a.box(l_x__1, (l_yy + ((l_d == true) ? 2 : 0)), l_u, l_kh, 8, ((l_d == true) ? (-868018) : (-594984)));
this.a.txt(l_l, (l_x__1 + (l_u / 2)), ((l_yy + (l_kh / 2)) + ((l_d == true) ? 2 : 0)), kg_U.min(20, (l_kh * 0.5)), (-14016707), true, 0, (l_u - 4));
this.a.spot(l_x__1, l_yy, l_u, l_kh, () { l_gthis.put(l_l); }); } }
(l_y__1 = (l_y__1 + ((l_kr * (l_kh + 5)) + 2)));
this.a.btn('⌫', (l_kx0 + 8), l_y__1, ((l_kw - 24) / 2), 42, this.erase, false, null);
if ((this.hints > 0)) { this.a.btn(hxAdd(hxAdd(hxAdd(hxAdd('💡 ', this.a.T('Reveal a letter', null)), ' ('), this.hints), ')'), ((l_kx0 + 16) + ((l_kw - 24) / 2)), l_y__1, ((l_kw - 24) / 2), 42, this.hint, false, null); } else { this.a.btn(hxAdd('✔ ', this.a.T('Check my answers', null)), ((l_kx0 + 16) + ((l_kw - 24) / 2)), l_y__1, ((l_kw - 24) / 2), 42, () { hxField(hxGet(l_gthis.menu(), ((l_gthis.race == null) ? 1 : 0)), 'f')(); }, false, null); } }
  dynamic wordDone(dynamic l_k) { { dynamic l_g = 0;
dynamic l_g__1 = this.ps;
while ((l_g < l_g__1.length)) { dynamic l_p = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.len(l_p);
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)) == l_k) && (this.solved(l_p) == true))) { return true; } } } } }
return false; }
  dynamic go(dynamic l_d) { dynamic l_i = hxMod(((HxArr.indexOf(this.ps, this.cur, null) + l_d) + this.ps.length), this.ps.length);
(this.cur = hxGet(this.ps, l_i));
(this.ci = 0);
this.free();
this.a.sound('tap', 0.5); }
  dynamic free() { dynamic l_g = 0;
dynamic l_g__1 = this.len(this.cur);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = this.cur;
dynamic l_v = this.val.get(((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)));
if (((l_v == null) || (l_v == ''))) { { (this.ci = l_i);
return null; } } } }
  dynamic put(dynamic l_l) { if ((this.ended == true)) { return null; }
dynamic l_p = this.cur;
dynamic l_i = this.ci;
dynamic l_k = ((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i));
this.mark.remove(l_k);
this.val.set(l_k, l_l);
this.a.sound('step', 0.6);
dynamic l_j = this.ci;
while ((this.ci < (this.len(this.cur) - 1))) { hxPost(this.ci, this.ci = this.ci + 1);
dynamic l_p__1 = this.cur;
dynamic l_i__1 = this.ci;
dynamic l_v = this.val.get(((((hxField(l_p__1, 'r') + (hxField(l_p__1, 'dr') * l_i__1)) * 100) + hxField(l_p__1, 'c')) + (hxField(l_p__1, 'dc') * l_i__1)));
dynamic l_tmp;
if (!((l_v == null) || (l_v == ''))) { { dynamic l_p__2 = this.cur;
dynamic l_i__2 = this.ci;
(l_tmp = (l_v != this.at.get(((((hxField(l_p__2, 'r') + (hxField(l_p__2, 'dr') * l_i__2)) * 100) + hxField(l_p__2, 'c')) + (hxField(l_p__2, 'dc') * l_i__2))))); } } else { (l_tmp = true); }
if ((l_tmp == true)) { break; } }
if (((this.ci == l_j) && (this.ci < (this.len(this.cur) - 1)))) { hxPost(this.ci, this.ci = this.ci + 1); }
if ((this.solved(this.cur) == true)) { this.a.sound('good', null); }
this.check(); }
  dynamic erase() { if ((this.ended == true)) { return null; }
dynamic l_p = this.cur;
dynamic l_i = this.ci;
dynamic l_k = ((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i));
if ((((this.val.get(l_k) == null) || (this.val.get(l_k) == '')) && (this.ci > 0))) { { hxPost(this.ci, this.ci = this.ci - 1);
dynamic l_p__1 = this.cur;
dynamic l_i__1 = this.ci;
(l_k = ((((hxField(l_p__1, 'r') + (hxField(l_p__1, 'dr') * l_i__1)) * 100) + hxField(l_p__1, 'c')) + (hxField(l_p__1, 'dc') * l_i__1))); } }
this.val.set(l_k, '');
this.mark.remove(l_k);
this.a.sound('tap', 0.5); }
  dynamic hint() { if (((this.hints <= 0) || (this.ended == true))) { return null; }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.len(this.cur);
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_p = this.cur;
dynamic l_tmp = this.val.get(((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)));
dynamic l_p__1 = this.cur;
if ((l_tmp != this.at.get(((((hxField(l_p__1, 'r') + (hxField(l_p__1, 'dr') * l_i)) * 100) + hxField(l_p__1, 'c')) + (hxField(l_p__1, 'dc') * l_i))))) { { dynamic l_p__2 = this.cur;
HxArr.push(l_g, ((((hxField(l_p__2, 'r') + (hxField(l_p__2, 'dr') * l_i)) * 100) + hxField(l_p__2, 'c')) + (hxField(l_p__2, 'dc') * l_i))); } } } }
dynamic l_l = l_g;
if ((l_l.length == 0)) { { dynamic l_g__3 = <dynamic>[];
{ dynamic l_k = this.at.keys();
while ((hxField(l_k, 'hasNext')() == true)) { dynamic l_k__1 = hxField(l_k, 'next')();
if ((this.val.get(l_k__1) != this.at.get(l_k__1))) { HxArr.push(l_g__3, l_k__1); } } }
(l_l = l_g__3); } }
if ((l_l.length == 0)) { return null; }
dynamic l_k__2 = kg_U.pick(l_l);
{ dynamic l_this_ = this.val;
dynamic l_v = this.at.get(l_k__2);
l_this_.set(l_k__2, l_v); }
this.mark.remove(l_k__2);
hxPost(this.hints, this.hints = this.hints - 1);
hxPost(this.used, this.used = this.used + 1);
if ((this.race != null)) { (this.extra = (this.extra + 20)); }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.ps;
while ((l_g__4 < l_g__5.length)) { dynamic l_p__3 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
{ dynamic l_g__6 = 0;
dynamic l_g__7 = this.len(l_p__3);
while ((l_g__6 < l_g__7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
if ((((((hxField(l_p__3, 'r') + (hxField(l_p__3, 'dr') * l_i__1)) * 100) + hxField(l_p__3, 'c')) + (hxField(l_p__3, 'dc') * l_i__1)) == l_k__2)) { { dynamic l_this___1 = this.gone;
dynamic l_k__3 = hxField(l_p__3, 'w');
dynamic l_v__1 = kg_U.clampI((this.gone.get(hxField(l_p__3, 'w')) + 2), 0, 10);
l_this___1.set(l_k__3, l_v__1); } } } } } }
this.a.sound('flip', null);
this.free();
this.check(); }
  dynamic check() { { dynamic l_k = this.at.keys();
while ((hxField(l_k, 'hasNext')() == true)) { dynamic l_k__1 = hxField(l_k, 'next')();
if ((this.val.get(l_k__1) != this.at.get(l_k__1))) { return null; } } }
dynamic l_s = this.secs();
dynamic l_t = hxInt(l_s);
dynamic l_pt = this.points();
this.finish(<String, dynamic>{'ms': hxInt((l_s * 1000)), 'hints': this.used}, this.a.T('Crossword complete in {0}:{1}!', <dynamic>[hxInt((l_t / 60)), hxAdd(((hxMod(l_t, 60) < 10) ? '0' : ''), hxMod(l_t, 60))]), ((this.race != null) ? '' : hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('⭐ ', l_pt), ' / '), (this.ps.length * 10)), '\n'), this.bestLine(l_pt, false, (dynamic l_x) { return hxAdd('⭐ ', hxInt(l_x)); })))); }
  dynamic down(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / this.q));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.q));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= this.cols)) || (l_r >= this.rows))) { return null; }
if ((this.a.rtl == true)) { (l_c = ((this.cols - 1) - l_c)); }
dynamic l_k = ((((l_r + this.r0) * 100) + l_c) + this.c0);
if (!(this.at.exists(l_k) == true)) { return null; }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.ps;
while ((l_g__1 < l_g__2.length)) { dynamic l_p = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_j = (-1);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.len(l_p);
while ((l_g__3 < l_g__4)) { dynamic l_i = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if ((((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)) == l_k)) { (l_j = l_i); } } }
if ((l_j >= 0)) { HxArr.push(l_g, <String, dynamic>{'p': l_p, 'i': l_j}); } } }
dynamic l_l = l_g;
dynamic l_p__1 = this.cur;
dynamic l_i__1 = this.ci;
dynamic l_here = (((((hxField(l_p__1, 'r') + (hxField(l_p__1, 'dr') * l_i__1)) * 100) + hxField(l_p__1, 'c')) + (hxField(l_p__1, 'dc') * l_i__1)) == l_k);
dynamic l_pick0 = hxGet(l_l, 0);
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_l.length)) { dynamic l_z = hxGet(l_l, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((((l_here == true) ? (hxField(l_z, 'p') != this.cur) : (hxField(l_z, 'p') == this.cur)) == true)) { (l_pick0 = l_z); } } }
(this.cur = hxField(l_pick0, 'p'));
(this.ci = hxField(l_pick0, 'i'));
this.a.sound('tap', 0.5); }
  dynamic key(dynamic l_k) { if ((l_k == 'Backspace')) { { this.erase();
return true; } }
if ((l_k == 'Enter')) { { this.go(1);
return true; } }
if ((HxStr.indexOf(l_k, 'Arrow', null) == 0)) { { dynamic l_m = ((l_k == 'ArrowUp') ? (-100) : ((l_k == 'ArrowDown') ? 100 : (((l_k == 'ArrowLeft') != this.a.rtl) ? (-1) : 1)));
dynamic l_p = this.cur;
dynamic l_i = this.ci;
dynamic l_t = (((((hxField(l_p, 'r') + (hxField(l_p, 'dr') * l_i)) * 100) + hxField(l_p, 'c')) + (hxField(l_p, 'dc') * l_i)) + l_m);
if ((this.at.exists(l_t) == true)) { { dynamic l_v = ((l_m == 100) || (l_m == (-100)));
dynamic l_b = null;
{ dynamic l_g = 0;
dynamic l_g__1 = this.ps;
while ((l_g < l_g__1.length)) { dynamic l_p__1 = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.len(l_p__1);
while ((l_g__2 < l_g__3)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((((((hxField(l_p__1, 'r') + (hxField(l_p__1, 'dr') * l_i__1)) * 100) + hxField(l_p__1, 'c')) + (hxField(l_p__1, 'dc') * l_i__1)) == l_t) && ((l_b == null) || ((hxField(l_p__1, 'dr') == 1) == l_v)))) { (l_b = <String, dynamic>{'p': l_p__1, 'i': l_i__1}); } } } } }
if ((l_b != null)) { { (this.cur = hxField(l_b, 'p'));
(this.ci = hxField(l_b, 'i')); } } } }
return true; } }
dynamic l_u = HxStr.toUpperCase(l_k);
if ((HxArr.indexOf(this.keys, l_u, null) >= 0)) { { this.put(l_u);
return true; } }
return false; }
  void nw_kg_Cross(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_VerseB extends kg_Puzzle {
  static dynamic KEEP = ',God,Lord,I,Gott,Ehre,Κύριος,Dios,Jehová,Dieu,L’Éternel,Бог,Господь,Господ,Deus,Gij,Bóg,Pan,Allah,Akulah,Firman-Mu,Gud,Bwana,Mungu,Dumnezeu,Tanrı,Rab,Rab\'be,Rab\'bin,Rab\'de,';
  static dynamic MARKS = '.,;:!?·…“”„«»‹›"()[]—–،؛؟۔।。，；：！？、';
  static dynamic bare(dynamic l_w) { dynamic l_x = 0;
dynamic l_y = l_w.length;
while (((l_x < l_y) && ((HxStr.indexOf(kg_VerseB.MARKS, HxStr.charAt(l_w, l_x), null) >= 0) || (HxStr.charAt(l_w, l_x) == '‘')))) { (l_x = l_x + 1); }
while (((l_y > l_x) && (HxStr.indexOf(kg_VerseB.MARKS, HxStr.charAt(l_w, (l_y - 1)), null) >= 0))) { (l_y = l_y - 1); }
return HxStr.substring(l_w, l_x, l_y); }
  static dynamic small(dynamic l_w) { if (((HxStr.indexOf(kg_VerseB.KEEP, hxAdd(hxAdd(',', l_w), ','), null) >= 0) || ((l_w.length > 1) && (HxStr.toUpperCase(l_w) == l_w)))) { return l_w; }
dynamic l_c = HxStr.charAt(l_w, 0);
return hxAdd(((l_c == 'İ') ? 'i' : HxStr.toLowerCase(l_c)), HxStr.substr(l_w, 1, null)); }
  static dynamic parts(dynamic l_a, dynamic l_t) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = kg_Bank.split(l_a, l_t);
while ((l_g__1 < l_g__2.length)) { dynamic l_w = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, kg_VerseB.bare(l_w)); } }
dynamic l_o = l_g;
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_o.length)) { dynamic l_w__1 = hxGet(l_o, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((l_w__1 != '')) { HxArr.push(l_g__3, l_w__1); } } }
(l_o = l_g__3);
if (((l_a.level != 'easy') && (l_o.length > 0))) { (hxSet(l_o, 0, kg_VerseB.small(hxGet(l_o, 0)))); }
return l_o; }
  static dynamic all(dynamic l_a) { dynamic l_l = hxField(kg_Bank.extra(l_a), 'verses');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_v = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_t = l_a.T(hxField(l_v, 't'), null);
HxArr.push(l_g, <String, dynamic>{'t': l_t, 'ref': l_a.ref(hxField(l_v, 'ref')), 'n': kg_VerseB.parts(l_a, l_t).length}); } }
return l_g; }
  dynamic vs;
  dynamic i = 0;
  dynamic words;
  dynamic tiles = <dynamic>[];
  dynamic got = <dynamic>[];
  dynamic red = <dynamic>[];
  dynamic score = 0;
  dynamic miss = 0;
  dynamic wait = false;
  dynamic verdict = '';
  dynamic R;
  dynamic hinted = false;
  dynamic shake = 0.0;
  dynamic make() { dynamic l_l = kg_VerseB.all(this.a);
dynamic l_lv = this.a.level;
dynamic l_r = (this.race != null);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_v = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((((l_r == true) ? ((hxField(l_v, 'n') >= 4) && (hxField(l_v, 'n') <= ((l_lv == 'hard') ? 22 : ((l_lv == 'medium') ? 16 : 11)))) : ((l_lv == 'easy') ? (hxField(l_v, 'n') <= 8) : ((l_lv == 'medium') ? ((hxField(l_v, 'n') >= 6) && (hxField(l_v, 'n') <= 13)) : ((hxField(l_v, 'n') >= 9) && (hxField(l_v, 'n') <= 26))))) == true)) { HxArr.push(l_g, l_v); } } }
dynamic l_f = l_g;
if ((l_f.length < 5)) { { dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_v__1 = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_v__1, 'n') <= 26)) { HxArr.push(l_g__2, l_v__1); } } }
(l_f = l_g__2); } }
dynamic l_o = HxArr.slice(kg_U.shuffle(l_f), 0, (() { if ((l_r == true)) { { 
return ((l_lv == 'easy') ? 2 : 3); } } else { return 5; } })());
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_o.length)) { dynamic l_v__2 = hxGet(l_o, l_g__5);
(l_g__5 = l_g__5 + 1);
HxArr.push(l_g__4, <String, dynamic>{'t': hxField(l_v__2, 't'), 'ref': hxField(l_v__2, 'ref')}); } }
return <String, dynamic>{'vs': l_g__4, 'seed': kg_U.ri(1, 999999999)}; }
  dynamic ready() { dynamic l_l = hxField(this.ch, 'vs');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_v = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': hxField(l_v, 't'), 'ref': hxField(l_v, 'ref')}); } }
(this.vs = l_g);
(this.R = kg_U.rng(hxField(this.ch, 'seed')));
this.round(); }
  dynamic round() { (this.words = kg_VerseB.parts(this.a, hxField(hxGet(this.vs, this.i), 't')));
(this.got = <dynamic>[]);
(this.red = <dynamic>[]);
(this.verdict = '');
(this.wait = false);
(this.hinted = false);
dynamic l_l = HxArr.copy(this.words);
if (((this.race == null) && (this.a.level == 'hard'))) { { dynamic l_lo = kg_Bank.local(this.a);
dynamic l_d = (((l_lo != null) && (hxField(l_lo, 'decoys') != null)) ? hxField(l_lo, 'decoys') : <dynamic>['sheep', 'bread', 'river', 'mountain', 'king', 'star', 'fish', 'door', 'joy', 'wind', 'stone', 'gold']);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_d.length)) { dynamic l_x = hxGet(l_d, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((HxStr.indexOf(HxStr.toLowerCase(hxField(hxGet(this.vs, this.i), 't')), l_x, null) < 0)) { HxArr.push(l_g, l_x); } } }
(l_l = HxArr.concat(l_l, HxArr.slice(kg_U.shuffle(l_g), 0, 3))); } }
dynamic l_k = (l_l.length - 1);
while ((l_k > 0)) { dynamic l_j = hxInt((this.R() * (l_k + 1)));
dynamic l_t = hxGet(l_l, l_k);
(hxSet(l_l, l_k, hxGet(l_l, l_j)));
(hxSet(l_l, l_j, l_t));
(l_k = l_k - 1); }
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_w = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, <String, dynamic>{'w': l_w, 'x': 0.0, 'y': 0.0, 'ww': 0.0, 'used': false}); } }
(this.tiles = l_g__2); }
  dynamic help() { return this.a.T('Tap the words in the right order…', null); }
  dynamic step(dynamic l_dt) { dynamic l_m = (this.shake > 0);
if ((l_m == true)) { (this.shake = (this.shake - l_dt)); }
if (!(super.step(l_dt) == true)) { return l_m; } else { return true; } }
  dynamic flow(dynamic l_l, dynamic l_bw, dynamic l_f) { dynamic l_gap = ((this.a.lg == 'zh') ? 3.0 : 8.0);
dynamic l_x = 0.0;
dynamic l_y = 0.0;
{ dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_ww = this.p.width(hxGet(l_l, l_k), 21, true);
if ((((l_x + l_ww) > l_bw) && (l_x > 0))) { { (l_x = 0);
(l_y = (l_y + 34)); } }
if ((l_f != null)) { l_f(l_k, ((this.a.rtl == true) ? ((l_bw - l_x) - l_ww) : l_x), l_y, l_ww); }
(l_x = (l_x + (l_ww + l_gap))); } }
return (l_y + 34); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-9745778), (-14412233));
dynamic l_tp = this.head(hxAdd(hxAdd(hxAdd(hxAdd((this.i + 1), ' / '), this.vs.length), ' · '), hxField(hxGet(this.vs, this.i), 'ref')), l_w, null);
dynamic l_bw = kg_U.min((l_w - 20), 760);
dynamic l_x0 = ((l_w - l_bw) / 2);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.got;
while ((l_g__1 < l_g__2.length)) { dynamic l_k = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxField(hxGet(this.tiles, l_k), 'w')); } }
dynamic l_l = l_g;
dynamic l_fh = this.flow(l_l, (l_bw - 32), null);
dynamic l_bh = kg_U.max(kg_U.max(130, (this.p.para(hxField(hxGet(this.vs, this.i), 't'), 0, 0, (l_bw - 32), 21, (-14016707), true, 0, false) + 34)), (kg_U.max(this.flow(this.words, (l_bw - 32), null), l_fh) + 24));
this.a.box(l_x0, (l_tp + 4), l_bw, (l_bh + 6), 18, 1140850688);
this.a.box(l_x0, l_tp, l_bw, l_bh, 18, (-1817));
this.a.edge(l_x0, l_tp, l_bw, l_bh, 18, (-868018), 2);
if ((this.wait == true)) { { dynamic l_ph = this.p.para(hxField(hxGet(this.vs, this.i), 't'), 0, 0, (l_bw - 32), 21, (-14016707), true, 0, false);
this.p.para(hxField(hxGet(this.vs, this.i), 't'), (l_x0 + 16), (l_tp + ((l_bh - l_ph) / 2)), (l_bw - 32), 21, (-14016707), true, 0, true); } } else { if ((l_l.length == 0)) { this.p.para(this.a.T('Tap the words in the right order…', null), (l_x0 + 16), ((l_tp + (l_bh / 2)) - 12), (l_bw - 32), 17, (-6647890), false, 0, true); } else { { dynamic l_oy = (l_tp + ((l_bh - l_fh) / 2));
dynamic l_sx = ((this.shake > 0) ? (HxMath.sin((this.shake * 50)) * 4) : 0.0);
this.flow(l_l, (l_bw - 32), (dynamic l_k__1, dynamic l_x, dynamic l_y, dynamic l_ww) { dynamic l_bad = ((l_gthis.red.length > l_k__1) && (hxGet(l_gthis.red, l_k__1) == true));
if ((l_bad == true)) { l_gthis.a.box((((l_x0 + 13) + l_x) + l_sx), ((l_oy + l_y) + 2), (l_ww + 6), 30, 8, (-608084)); }
l_gthis.a.txt(hxGet(l_l, l_k__1), ((((l_x0 + 16) + l_x) + (l_ww / 2)) + ((l_bad == true) ? l_sx : 0)), ((l_oy + l_y) + 17), 21, ((l_bad == true) ? (-4179669) : (-14016707)), true, null, null);
l_gthis.a.spot(((l_x0 + 12) + l_x), (l_oy + l_y), (l_ww + 8), 34, () { l_gthis.back1(l_k__1); }); }); } } }
if ((this.verdict != '')) { this.a.txt(this.verdict, (l_w / 2), ((l_tp + l_bh) + 22), 17, (-868018), true, 0, (l_w - 30)); }
dynamic l_y0 = ((l_tp + l_bh) + 42);
dynamic l_sz = 19.0;
dynamic l_tot = 0.0;
while (true) { dynamic l_x__1 = 0.0;
dynamic l_y__1 = 0.0;
dynamic l_lh = (l_sz * 2.35);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.tiles;
while ((l_g__3 < l_g__4.length)) { dynamic l_t = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
(hxPut(l_t, 'ww', (this.p.width(hxField(l_t, 'w'), l_sz, true) + (l_sz * 1.5))));
if ((((l_x__1 + hxField(l_t, 'ww')) > l_bw) && (l_x__1 > 0))) { { (l_x__1 = 0);
(l_y__1 = (l_y__1 + (l_lh + 8))); } }
(hxPut(l_t, 'x', l_x__1));
(hxPut(l_t, 'y', l_y__1));
(l_x__1 = (l_x__1 + (hxField(l_t, 'ww') + 8))); } }
(l_tot = (l_y__1 + l_lh));
if (((l_tot < (((l_h - l_y0) - this.a.bottom) - 66)) || (l_sz < 11))) { break; }
(l_sz = l_sz - 1); }
dynamic l_k__2 = 0;
while ((l_k__2 < this.tiles.length)) { dynamic l_j = l_k__2;
dynamic l_e = 0.0;
while (((l_j < this.tiles.length) && (hxField(hxGet(this.tiles, l_j), 'y') == hxField(hxGet(this.tiles, l_k__2), 'y')))) { (l_e = (hxField(hxGet(this.tiles, l_j), 'x') + hxField(hxGet(this.tiles, l_j), 'ww')));
(l_j = l_j + 1); }
dynamic l_off = ((l_bw - l_e) / 2);
{ dynamic l_g__5 = l_k__2;
dynamic l_g__6 = l_j;
while ((l_g__5 < l_g__6)) { dynamic l_z = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_t__1 = hxGet(this.tiles, l_z);
dynamic l_ix = l_z;
dynamic l_x__2 = ((l_x0 + l_off) + ((this.a.rtl == true) ? ((l_e - hxField(l_t__1, 'x')) - hxField(l_t__1, 'ww')) : hxField(l_t__1, 'x')));
dynamic l_y__2 = (l_y0 + hxField(l_t__1, 'y'));
dynamic l_hh = (l_sz * 2.35);
this.p.save();
if ((hxField(l_t__1, 'used') == true)) { this.p.alpha(0.22); }
dynamic l_d = this.a.pressed(l_x__2, l_y__2, hxField(l_t__1, 'ww'), l_hh);
this.a.box(l_x__2, (l_y__2 + 3), hxField(l_t__1, 'ww'), l_hh, 11, 1073741824);
this.a.box(l_x__2, (l_y__2 + ((l_d == true) ? 2 : 0)), hxField(l_t__1, 'ww'), l_hh, 11, (-922885));
this.a.txt(hxField(l_t__1, 'w'), (l_x__2 + (hxField(l_t__1, 'ww') / 2)), ((l_y__2 + (l_hh / 2)) + ((l_d == true) ? 2 : 0)), l_sz, (-12901272), true, null, null);
this.p.restore();
if (!(hxField(l_t__1, 'used') == true)) { this.a.spot(l_x__2, l_y__2, hxField(l_t__1, 'ww'), l_hh, () { l_gthis.tap(l_ix); }); } } }
(l_k__2 = l_j); }
if (((this.wait == true) || (this.ended == true))) { return null; }
dynamic l_by = ((l_h - this.a.bottom) - 54);
if ((this.got.length > 0)) { this.a.btn(hxAdd('↶ ', this.a.T('Undo', null)), ((l_w / 2) - 75), l_by, 150, 42, () { l_gthis.back1((l_gthis.got.length - 1)); }, false, null); } else { if ((this.race == null)) { this.a.btn(hxAdd('💡 ', this.a.T('Show first word', null)), ((l_w / 2) - 110), l_by, 220, 42, () { dynamic l_g__7 = 0;
dynamic l_g__8 = l_gthis.tiles.length;
while ((l_g__7 < l_g__8)) { dynamic l_z__1 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
if ((hxField(hxGet(l_gthis.tiles, l_z__1), 'w') == hxGet(l_gthis.words, 0))) { { (l_gthis.hinted = true);
l_gthis.tap(l_z__1);
return null; } } } }, false, null); } } }
  dynamic back1(dynamic l_k) { if (((((this.wait == true) || (this.ended == true)) || (l_k < 0)) || (l_k >= this.got.length))) { return null; }
(hxPut(hxGet(this.tiles, hxGet(this.got, l_k)), 'used', false));
HxArr.splice(this.got, l_k, 1);
(this.red = <dynamic>[]);
(this.verdict = '');
this.a.sound('tap', null);
this.a.touch(); }
  dynamic tap(dynamic l_k) { if (((((this.wait == true) || (this.ended == true)) || (hxField(hxGet(this.tiles, l_k), 'used') == true)) || (this.got.length >= this.words.length))) { return null; }
(hxPut(hxGet(this.tiles, l_k), 'used', true));
HxArr.push(this.got, l_k);
(this.red = <dynamic>[]);
(this.verdict = '');
this.a.sound('step', null);
if ((this.got.length == this.words.length)) { this.look(); }
this.a.touch(); }
  dynamic look() { dynamic l_gthis = this;
dynamic l_n = this.words.length;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.got;
while ((l_g__1 < l_g__2.length)) { dynamic l_k = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxField(hxGet(this.tiles, l_k), 'w')); } }
dynamic l_g__3 = l_g;
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
dynamic l_g__6 = (l_n + 1);
while ((l_g__5 < l_g__6)) { dynamic l_x = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
dynamic l_g__9 = (l_n + 1);
while ((l_g__8 < l_g__9)) { dynamic l_y = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
HxArr.push(l_g__7, 0); } }
HxArr.push(l_g__4, l_g__7); } }
dynamic l_L = l_g__4;
dynamic l_x__1 = (l_n - 1);
while ((l_x__1 >= 0)) { dynamic l_y__1 = (l_n - 1);
while ((l_y__1 >= 0)) { (hxSet(hxGet(l_L, l_x__1), l_y__1, ((hxGet(l_g__3, l_x__1) == hxGet(this.words, l_y__1)) ? (hxGet(hxGet(l_L, (l_x__1 + 1)), (l_y__1 + 1)) + 1) : ((hxGet(hxGet(l_L, (l_x__1 + 1)), l_y__1) > hxGet(hxGet(l_L, l_x__1), (l_y__1 + 1))) ? hxGet(hxGet(l_L, (l_x__1 + 1)), l_y__1) : hxGet(hxGet(l_L, l_x__1), (l_y__1 + 1))))));
(l_y__1 = l_y__1 - 1); }
(l_x__1 = l_x__1 - 1); }
if ((hxGet(hxGet(l_L, 0), 0) == l_n)) { { this.a.sound('good', null);
(this.wait = true);
(this.verdict = hxAdd('⭐ ', this.a.T('Well done!', null)));
if (!(this.hinted == true)) { hxPost(this.score, this.score = this.score + 1); }
this.a.after(2.2, () { hxPost(l_gthis.i, l_gthis.i = l_gthis.i + 1);
if ((l_gthis.i >= l_gthis.vs.length)) { l_gthis.end(); } else { l_gthis.round(); } });
return null; } }
dynamic l_g__10 = <dynamic>[];
{ dynamic l_g__11 = 0;
dynamic l_g__12 = l_n;
while ((l_g__11 < l_g__12)) { dynamic l_p_ = hxPost(l_g__11, l_g__11 = l_g__11 + 1);
HxArr.push(l_g__10, true); } }
(this.red = l_g__10);
dynamic l_u = 0;
dynamic l_v = 0;
while (((l_u < l_n) && (l_v < l_n))) { if ((hxGet(l_g__3, l_u) == hxGet(this.words, l_v))) { { (hxSet(this.red, l_u, false));
(l_u = l_u + 1);
(l_v = l_v + 1); } } else { if ((hxGet(hxGet(l_L, (l_u + 1)), l_v) >= hxGet(hxGet(l_L, l_u), (l_v + 1)))) { (l_u = l_u + 1); } else { (l_v = l_v + 1); } } }
hxPost(this.miss, this.miss = this.miss + 1);
(this.extra = (this.extra + ((this.race != null) ? 4 : 2)));
(this.shake = 0.5);
(this.verdict = this.a.T('Try again', null));
this.a.sound('miss', 0.7); }
  dynamic end() { (this.i = (this.vs.length - 1));
dynamic l_s = this.secs();
this.finish(<String, dynamic>{'ms': hxInt((l_s * 1000)), 'wrong': this.miss}, hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Well done!', null), ' '), this.vs.length), ' 📜 · '), kg_U.clock(l_s)), ((this.race != null) ? '' : this.bestLine(hxInt(l_s), true, (dynamic l_x) { return kg_U.clock(l_x); }))); }
  void nw_kg_VerseB(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Order extends kg_Puzzle {
  dynamic rows = <dynamic>[];
  dynamic grab = (-1);
  dynamic gy = 0.0;
  dynamic dy = 0.0;
  dynamic tries = 0;
  dynamic y0 = 0.0;
  dynamic rh = 50.0;
  dynamic title = '';
  dynamic ok;
  dynamic wrong;
  dynamic lead = '';
  dynamic load(dynamic l_l) { dynamic l_o = kg_U.shuffle(l_l);
dynamic l_g = 0;
while ((hxPost(l_g, l_g = l_g + 1) < 20)) { dynamic l_s = true;
{ dynamic l_g__1 = 1;
dynamic l_g__2 = l_o.length;
while ((l_g__1 < l_g__2)) { dynamic l_k = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxField(hxGet(l_o, l_k), 'i') < hxField(hxGet(l_o, (l_k - 1)), 'i'))) { (l_s = false); } } }
if (!(l_s == true)) { break; }
(l_o = kg_U.shuffle(l_o)); }
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_o.length)) { dynamic l_x = hxGet(l_o, l_g__4);
(l_g__4 = l_g__4 + 1);
HxArr.push(l_g__3, <String, dynamic>{'t': hxField(l_x, 't'), 'sub': hxField(l_x, 'sub'), 'i': hxField(l_x, 'i'), 'y': -1.0, 'st': 0}); } }
(this.rows = l_g__3); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
{ dynamic l_g = 0;
dynamic l_g__1 = this.rows.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_r = hxGet(this.rows, l_k);
dynamic l_ty = (l_k * this.rh);
if ((hxField(l_r, 'y') < 0)) { (hxPut(l_r, 'y', l_ty)); }
if ((l_k == this.grab)) { continue; }
dynamic l_d = (l_ty - hxField(l_r, 'y'));
if ((HxMath.abs(l_d) > 0.5)) { { (hxPut(l_r, 'y', (hxField(l_r, 'y') + (l_d * kg_U.min(1, (l_dt * 16))))));
(l_m = true); } } else { (hxPut(l_r, 'y', l_ty)); } } }
if (!((super.step(l_dt) == true) || (l_m == true))) { return (this.grab >= 0); } else { return true; } }
  dynamic list(dynamic l_w, dynamic l_top, dynamic l_bot) { dynamic l_gthis = this;
dynamic l_bw = kg_U.min((l_w - 20), 620);
dynamic l_x = ((l_w - l_bw) / 2);
dynamic l_old = this.rh;
(this.rh = kg_U.min(62, ((l_bot - l_top) / this.rows.length)));
if ((l_old != this.rh)) { { dynamic l_g = 0;
dynamic l_g__1 = this.rows.length;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
(hxPut(hxGet(this.rows, l_k), 'y', (l_k * this.rh))); } } }
(this.y0 = (l_top + (((l_bot - l_top) - (this.rh * this.rows.length)) / 2)));
dynamic l_one; l_one = (dynamic l_k__1) { dynamic l_r = hxGet(l_gthis.rows, l_k__1);
dynamic l_y = (l_gthis.y0 + ((l_k__1 == l_gthis.grab) ? ((l_gthis.gy - l_gthis.y0) - l_gthis.dy) : kg_U.max(0, hxField(l_r, 'y'))));
dynamic l_g__2 = (l_k__1 == l_gthis.grab);
l_gthis.a.box((l_x + ((l_g__2 == true) ? 3 : 0)), (l_y + 5), l_bw, (l_gthis.rh - 6), 12, ((l_g__2 == true) ? 1711276032 : 1073741824));
l_gthis.a.box(l_x, (l_y + 1), l_bw, (l_gthis.rh - 6), 12, ((hxField(l_r, 'st') == 1) ? (-3281973) : ((hxField(l_r, 'st') == 2) ? (-470072) : ((l_g__2 == true) ? (-3912) : (-1817)))));
dynamic l_q = ((l_gthis.a.rtl == true) ? (-1) : 1);
dynamic l_e = ((l_gthis.a.rtl == true) ? (l_x + l_bw) : l_x);
l_gthis.a.disc((l_e + (l_q * 24)), ((l_y + (l_gthis.rh / 2)) - 2), kg_U.min(14, (l_gthis.rh * 0.3)), (-12901272));
l_gthis.a.txt(hxAdd('', (l_k__1 + 1)), (l_e + (l_q * 24)), ((l_y + (l_gthis.rh / 2)) - 2), 14, (-1), true, null, null);
dynamic l_two = ((hxField(l_r, 'sub') != '') && (l_gthis.rh > 44));
l_gthis.a.txt(hxField(l_r, 't'), (l_e + (l_q * 48)), ((l_y + (l_gthis.rh / 2)) - ((l_two == true) ? 10 : 2)), kg_U.min(17, (l_gthis.rh * 0.36)), (-14016707), true, (-l_q), (l_bw - 84));
if ((l_two == true)) { l_gthis.a.txt(hxField(l_r, 'sub'), (l_e + (l_q * 48)), ((l_y + (l_gthis.rh / 2)) + 11), 12, (-7701858), false, (-l_q), (l_bw - 84)); }
{ l_gthis.a.seg((l_e + (l_q * (l_bw - 26))), ((l_y + (l_gthis.rh / 2)) - 8), (l_e + (l_q * (l_bw - 12))), ((l_y + (l_gthis.rh / 2)) - 8), 1715481184, 2);
l_gthis.a.seg((l_e + (l_q * (l_bw - 26))), (((l_y + (l_gthis.rh / 2)) - 8) + 6), (l_e + (l_q * (l_bw - 12))), (((l_y + (l_gthis.rh / 2)) - 8) + 6), 1715481184, 2);
l_gthis.a.seg((l_e + (l_q * (l_bw - 26))), (((l_y + (l_gthis.rh / 2)) - 8) + 12), (l_e + (l_q * (l_bw - 12))), (((l_y + (l_gthis.rh / 2)) - 8) + 12), 1715481184, 2); } };
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.rows.length;
while ((l_g__3 < l_g__4)) { dynamic l_k__2 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if ((l_k__2 != this.grab)) { l_one(l_k__2); } } }
if ((this.grab >= 0)) { l_one(this.grab); } }
  dynamic down(dynamic l_x, dynamic l_y) { if (((this.over == true) || (this.rows.length == 0))) { return null; }
dynamic l_k = HxMath.floor(((l_y - this.y0) / this.rh));
if (((l_k < 0) || (l_k >= this.rows.length))) { return null; }
(this.grab = l_k);
(this.gy = l_y);
(this.dy = (l_y - (this.y0 + (l_k * this.rh))));
this.a.sound('tap', 0.5); }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.grab < 0)) { return null; }
(this.gy = l_y);
dynamic l_k = kg_U.clampI(HxMath.floor(((((l_y - this.dy) - this.y0) / this.rh) + 0.5)), 0, (this.rows.length - 1));
if ((l_k != this.grab)) { { dynamic l_r = hxGet(HxArr.splice(this.rows, this.grab, 1), 0);
HxArr.insert(this.rows, l_k, l_r);
(this.grab = l_k);
(hxPut(l_r, 'y', (l_k * this.rh)));
{ dynamic l_g = 0;
dynamic l_g__1 = this.rows;
while ((l_g < l_g__1.length)) { dynamic l_z = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxPut(l_z, 'st', 0)); } }
this.a.sound('step', 0.6); } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.grab >= 0)) { { (hxPut(hxGet(this.rows, this.grab), 'y', ((this.gy - this.dy) - this.y0)));
(this.grab = (-1)); } } }
  dynamic test() { hxPost(this.tries, this.tries = this.tries + 1);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.rows;
while ((l_g__1 < l_g__2.length)) { dynamic l_r = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxField(l_r, 'i')); } }
dynamic l_s = l_g;
dynamic l_n = 0;
HxArr.sort(l_s, (dynamic l_x, dynamic l_y) { return (l_x - l_y); });
{ dynamic l_g__3 = 0;
dynamic l_g__4 = this.rows.length;
while ((l_g__3 < l_g__4)) { dynamic l_k = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
(hxPut(hxGet(this.rows, l_k), 'st', ((hxField(hxGet(this.rows, l_k), 'i') == hxGet(l_s, l_k)) ? 1 : 2)));
if ((hxField(hxGet(this.rows, l_k), 'st') == 1)) { (l_n = l_n + 1); } } }
if ((l_n == this.rows.length)) { { this.a.sound('good', null);
this.ok(); } } else { { this.a.sound('miss', null);
this.wrong(l_n, this.rows.length); } } }
  void nw_kg_Order(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Timeline extends kg_Order {
  dynamic make() { dynamic l_n = ((this.a.level == 'easy') ? 4 : ((this.a.level == 'medium') ? 6 : 9));
dynamic l_e = hxField(kg_Bank.extra(this.a), 'events');
return HxArr.slice(kg_U.shuffle(l_e), 0, l_n); }
  dynamic ready() { dynamic l_gthis = this;
dynamic l_l = this.ch;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_e = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxField(l_e, 't'), null), 'sub': this.a.ref(hxField(l_e, 'ref')), 'i': hxField(l_e, 'i')}); } }
this.load(l_g);
(this.ok = () { dynamic l_s = hxInt(l_gthis.clockT);
l_gthis.finish(null, hxAdd(hxAdd(l_gthis.a.T('You solved the puzzle!', null), ' '), kg_U.clock(l_s)), l_gthis.bestLine(l_s, true, (dynamic l_x) { return kg_U.clock(l_x); })); });
(this.wrong = (dynamic l_g__2, dynamic l_n) { l_gthis.a.say(l_gthis.a.T('{0} of {1} are in the right place (green). Keep going!', <dynamic>[l_g__2, l_n]), null); }); }
  dynamic help() { return this.a.T('Put Bible events in order, from Creation to Pentecost', null); }
  dynamic draw(dynamic l_w, dynamic l_h) { this.veil(l_w, l_h, (-5212614), (-11916782));
dynamic l_tp = this.head(this.a.T('Earliest at the top ↓ latest at the bottom', null), l_w, null);
this.list(l_w, (l_tp + 4), ((l_h - this.a.bottom) - 66));
if (!(this.ended == true)) { this.a.btn(hxAdd('✔ ', this.a.T('Check the order', null)), ((l_w / 2) - 120), ((l_h - this.a.bottom) - 58), 240, 46, this.test, null, null); } }
  void nw_kg_Timeline(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Order(l_a, l_ch, l_race); }
}
class kg_Books extends kg_Order {
  dynamic cards;
  dynamic k = 0;
  dynamic part = 1;
  dynamic miss = 0;
  dynamic fly = 0.0;
  dynamic side = 0;
  dynamic sx = 0.0;
  dynamic drag = 0.0;
  dynamic dragging = false;
  dynamic shake = 0.0;
  dynamic make() { return 1; }
  dynamic ready() { dynamic l_gthis = this;
dynamic l_B = hxField(kg_Bank.extra(this.a), 'books');
dynamic l_o = hxField(l_B, 'ot');
dynamic l_n = hxField(l_B, 'nt');
dynamic l_c = ((this.a.level == 'easy') ? 10 : ((this.a.level == 'medium') ? 16 : 24));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_o.length)) { dynamic l_x = hxGet(l_o, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'b': l_x, 't': 0}); } }
dynamic l_tmp = l_g;
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_n.length)) { dynamic l_x__1 = hxGet(l_n, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, <String, dynamic>{'b': l_x__1, 't': 1}); } }
(this.cards = HxArr.slice(kg_U.shuffle(HxArr.concat(l_tmp, l_g__2)), 0, l_c));
(this.ok = this.end);
(this.wrong = (dynamic l_g__4, dynamic l_n__1) { hxPost(l_gthis.miss, l_gthis.miss = l_gthis.miss + 1);
(l_gthis.extra = (l_gthis.extra + 3));
l_gthis.a.say(l_gthis.a.T('{0} of {1} are in the right place (green). Keep going!', <dynamic>[l_g__4, l_n__1]), null); }); }
  dynamic second() { (this.part = 2);
dynamic l_B = hxField(kg_Bank.extra(this.a), 'books');
dynamic l_l = kg_U.pick(<dynamic>[hxField(l_B, 'ot'), hxField(l_B, 'nt')]);
dynamic l_n = ((this.a.level == 'hard') ? 7 : 5);
dynamic l_s = kg_U.ri(0, (l_l.length - l_n));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = l_s;
dynamic l_g__2 = (l_s + l_n);
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxGet(l_l, l_i), null), 'sub': '', 'i': l_i}); } }
this.load(l_g); }
  dynamic end() { dynamic l_s = hxInt(this.secs());
this.finish(null, hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Well done!', null), ' ⏱ '), kg_U.clock(l_s)), ' · '), this.a.T('Mistakes', null)), ': '), this.miss), this.bestLine(l_s, true, (dynamic l_x) { return kg_U.clock(l_x); })); }
  dynamic help() { return this.a.T('Old or New Testament? Race the clock', null); }
  dynamic step(dynamic l_dt) { if ((this.shake > 0)) { (this.shake = (this.shake - l_dt)); }
if ((this.fly > 0)) { { (this.fly = (this.fly + (l_dt * 4)));
if ((this.fly >= 1)) { { (this.fly = 0);
(this.drag = 0);
hxPost(this.k, this.k = this.k + 1);
if ((this.k >= this.cards.length)) { { (this.k = this.cards.length);
if ((this.a.level == 'easy')) { this.end(); } else { this.second(); } } } } }
super.step(l_dt);
return true; } }
if (!(super.step(l_dt) == true)) { return (this.shake > 0); } else { return true; } }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-13668502), (-15585234));
dynamic l_tp = this.head(((this.part == 1) ? this.a.T('Part {0} · Old or New Testament? {1} of {2}', <dynamic>[1, kg_U.min((this.k + 1), this.cards.length), this.cards.length]) : this.a.T('Put these books in Bible order', null)), l_w, null);
if ((this.part == 2)) { { this.list(l_w, (l_tp + 4), ((l_h - this.a.bottom) - 66));
if (!(this.ended == true)) { this.a.btn(hxAdd('✔ ', this.a.T('Check the order', null)), ((l_w / 2) - 120), ((l_h - this.a.bottom) - 58), 240, 46, this.test, null, null); }
return null; } }
dynamic l_wide = (l_w > l_h);
dynamic l_bh = ((l_wide == true) ? 80.0 : 110.0);
dynamic l_by = (((l_h - this.a.bottom) - l_bh) - 16);
dynamic l_bw = ((kg_U.min(l_w, 760) - 36) / 2);
dynamic l_x0 = ((l_w - kg_U.min(l_w, 760)) / 2);
{ dynamic l_g = 0;
while ((l_g < 2)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_j = ((this.a.rtl == true) ? (1 - l_i) : l_i);
dynamic l_x = ((l_x0 + 12) + (l_i * (l_bw + 12)));
dynamic l_d = this.a.pressed(l_x, l_by, l_bw, l_bh);
this.a.box(l_x, (l_by + 4), l_bw, l_bh, 18, 1426063360);
this.a.shade(l_x, (l_by + ((l_d == true) ? 3 : 0)), l_bw, l_bh, 18, ((l_j == 0) ? (-2053803) : (-9659432)), ((l_j == 0) ? (-5871070) : (-13410148)));
this.a.txt(((l_j == 0) ? '📜' : '✝'), (l_x + (l_bw / 2)), (l_by + (l_bh * 0.32)), 30, (-1), true, null, null);
this.a.txt(this.a.T(((l_j == 0) ? 'Old Testament' : 'New Testament'), null), (l_x + (l_bw / 2)), (l_by + (l_bh * 0.72)), 18, (-1), true, 0, (l_bw - 14));
this.a.spot(l_x, l_by, l_bw, l_bh, () { l_gthis.answer(l_j); }); } }
{ dynamic l_g__1 = 0;
dynamic l_g__2 = <dynamic>[2, 1, 0];
while ((l_g__1 < l_g__2.length)) { dynamic l_z = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_c = (this.k + l_z);
if ((l_c >= this.cards.length)) { continue; }
dynamic l_cw = kg_U.min((l_w * 0.7), 320);
dynamic l_ch = kg_U.min((l_cw * 0.9), ((l_by - l_tp) - 50));
dynamic l_cx = ((l_w / 2) + ((l_z == 0) ? ((this.drag + ((this.fly > 0) ? ((this.sideX() - (l_w / 2)) * this.fly) : 0)) + ((this.shake > 0) ? (HxMath.sin((this.shake * 60)) * 7) : 0)) : 0));
dynamic l_cy = (((l_tp + ((l_by - l_tp) / 2)) + (l_z * 9)) + ((l_z == 0) ? ((this.fly * (l_by - l_tp)) * 0.5) : 0));
this.p.save();
this.p.move(l_cx, l_cy);
this.p.turn(((l_z == 0) ? (this.drag * 0.0008) : 0));
if (((l_z == 0) && (this.fly > 0))) { this.p.scale((1 - (this.fly * 0.7)), (1 - (this.fly * 0.7))); }
this.a.box((((-l_cw) / 2) + 2), (((-l_ch) / 2) + 6), l_cw, l_ch, 16, 1140850688);
this.a.shade(((-l_cw) / 2), ((-l_ch) / 2), l_cw, l_ch, 16, ((l_z == 0) ? (-8766674) : (-9817304)), (-11919592));
this.a.edge((((-l_cw) / 2) + 9), (((-l_ch) / 2) + 9), (l_cw - 18), (l_ch - 18), 11, (-856506034), 2);
if ((l_z == 0)) { { this.a.txt('📖', 0, ((-l_ch) * 0.2), 42, (-1), null, null, null);
this.a.txt(this.a.T(hxField(hxGet(this.cards, l_c), 'b'), null), 0, (l_ch * 0.17), 28, (-5720), true, 0, (l_cw - 40)); } }
this.p.restore(); } } }
  dynamic sideX() { dynamic l_i = ((this.a.rtl == true) ? (1 - this.side) : this.side);
return ((this.a.w / 2) + ((((l_i == 0) ? (-1) : 1) * kg_U.min(this.a.w, 760)) * 0.25)); }
  dynamic answer(dynamic l_t) { dynamic l_gthis = this;
if (((((this.fly > 0) || (this.part == 2)) || (this.k >= this.cards.length)) || (this.ended == true))) { return null; }
if ((hxField(hxGet(this.cards, this.k), 't') == l_t)) { { (this.side = l_t);
(this.fly = 0.01);
this.a.sound('collect', null); } } else { { hxPost(this.miss, this.miss = this.miss + 1);
(this.extra = (this.extra + 3));
(this.shake = 0.4);
this.a.sound('miss', null);
this.a.say(hxAdd(hxAdd(hxAdd(this.a.T(hxField(hxGet(this.cards, this.k), 'b'), null), ' → '), this.a.T(((hxField(hxGet(this.cards, this.k), 't') == 0) ? 'Old Testament' : 'New Testament'), null)), ' (+3 s)'), 2);
HxArr.push(this.cards, hxGet(this.cards, this.k));
(this.side = hxField(hxGet(this.cards, this.k), 't'));
this.a.after(0.5, () { if (((l_gthis.part == 1) && (l_gthis.fly == 0))) { (l_gthis.fly = 0.01); } }); } } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.part == 2)) { { super.down(l_x, l_y);
return null; } }
(this.sx = l_x);
(this.dragging = true); }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.part == 2)) { { super.move(l_x, l_y);
return null; } }
if (((this.dragging == true) && (this.fly == 0))) { (this.drag = (l_x - this.sx)); } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.part == 2)) { { super.up(l_x, l_y);
return null; } }
(this.dragging = false);
if (((HxMath.abs(this.drag) > 70) && (this.fly == 0))) { { dynamic l_r = (this.drag > 0);
(this.drag = 0);
this.answer(((l_r != this.a.rtl) ? 1 : 0)); } } else { if ((this.fly == 0)) { (this.drag = 0); } } }
  dynamic key(dynamic l_k) { if ((this.part == 2)) { { if ((l_k == 'Enter')) { this.test(); }
return true; } }
if ((l_k == 'ArrowLeft')) { this.answer(((this.a.rtl == true) ? 1 : 0)); } else { if ((l_k == 'ArrowRight')) { this.answer(((this.a.rtl == true) ? 0 : 1)); } else { return false; } }
return true; }
  void nw_kg_Books(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Order(l_a, l_ch, l_race); }
}
class kg_Memory extends kg_Puzzle {
  dynamic cards;
  dynamic open = <dynamic>[];
  dynamic moves = 0;
  dynamic found = 0;
  dynamic wait = 0.0;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic cw = 0.0;
  dynamic chh = 0.0;
  dynamic cols = 4;
  dynamic make() { dynamic l_n = ((this.a.level == 'easy') ? 6 : ((this.a.level == 'medium') ? 8 : 12));
dynamic l_l = hxField(kg_Bank.extra(this.a), 'pairs');
return HxArr.slice(kg_U.shuffle(l_l), 0, l_n); }
  dynamic ready() { dynamic l_l = this.ch;
dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxGet(l_l, l_i);
while ((l_g__2 < l_g__3.length)) { dynamic l_s = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
HxArr.push(l_o, <String, dynamic>{'id': l_i, 't': this.a.T(l_s, null), 'up': 0.0, 'want': 0.0, 'done': false, 'pop': 0.0}); } } } }
(this.cards = kg_U.shuffle(l_o)); }
  dynamic help() { return this.a.T('Find the matching pairs: a person and their story, a saint and their symbol.', null); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
if ((this.wait > 0)) { { (this.wait = (this.wait - l_dt));
(l_m = true);
if ((this.wait <= 0)) { { { dynamic l_g = 0;
dynamic l_g__1 = this.open;
while ((l_g < l_g__1.length)) { dynamic l_i = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxPut(hxGet(this.cards, l_i), 'want', 0)); } }
(this.open = <dynamic>[]);
this.a.sound('flip', 0.6); } } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.cards;
while ((l_g__2 < l_g__3.length)) { dynamic l_c = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxField(l_c, 'up') != hxField(l_c, 'want'))) { { (hxPut(l_c, 'up', (hxField(l_c, 'up') + ((((hxField(l_c, 'want') > hxField(l_c, 'up')) ? 1 : (-1)) * l_dt) * 4.5))));
(hxPut(l_c, 'up', kg_U.clamp(hxField(l_c, 'up'), 0, 1)));
(l_m = true); } }
if ((hxField(l_c, 'pop') > 0)) { { (hxPut(l_c, 'pop', (hxField(l_c, 'pop') - l_dt)));
(l_m = true); } } } }
if (!(super.step(l_dt) == true)) { return l_m; } else { return true; } }
  dynamic draw(dynamic l_w, dynamic l_h) { this.veil(l_w, l_h, (-7583138), (-13495521));
dynamic l_tp = this.head(this.a.T('Moves: {0}', <dynamic>[this.moves]), l_w, null);
dynamic l_n = this.cards.length;
dynamic l_aw = (l_w - 16);
dynamic l_ah = (((l_h - l_tp) - this.a.bottom) - 10);
dynamic l_best = 0.0;
{ { dynamic l_r = HxMath.ceil((l_n / 3));
dynamic l_q = (kg_U.min((l_aw / 3), ((l_ah / l_r) / 1.18)) * ((hxMod(l_n, 3) != 0) ? 0.7 : 1));
if ((l_q > l_best)) { { (l_best = l_q);
(this.cols = 3); } } }
{ dynamic l_r__1 = HxMath.ceil((l_n / 4));
dynamic l_q__1 = (kg_U.min((l_aw / 4), ((l_ah / l_r__1) / 1.18)) * ((hxMod(l_n, 4) != 0) ? 0.7 : 1));
if ((l_q__1 > l_best)) { { (l_best = l_q__1);
(this.cols = 4); } } }
{ dynamic l_r__2 = HxMath.ceil((l_n / 5));
dynamic l_q__2 = (kg_U.min((l_aw / 5), ((l_ah / l_r__2) / 1.18)) * ((hxMod(l_n, 5) != 0) ? 0.7 : 1));
if ((l_q__2 > l_best)) { { (l_best = l_q__2);
(this.cols = 5); } } }
{ dynamic l_r__3 = HxMath.ceil((l_n / 6));
dynamic l_q__3 = (kg_U.min((l_aw / 6), ((l_ah / l_r__3) / 1.18)) * ((hxMod(l_n, 6) != 0) ? 0.7 : 1));
if ((l_q__3 > l_best)) { { (l_best = l_q__3);
(this.cols = 6); } } }
{ dynamic l_r__4 = HxMath.ceil((l_n / 7));
dynamic l_q__4 = (kg_U.min((l_aw / 7), ((l_ah / l_r__4) / 1.18)) * ((hxMod(l_n, 7) != 0) ? 0.7 : 1));
if ((l_q__4 > l_best)) { { (l_best = l_q__4);
(this.cols = 7); } } }
{ dynamic l_r__5 = HxMath.ceil((l_n / 8));
dynamic l_q__5 = (kg_U.min((l_aw / 8), ((l_ah / l_r__5) / 1.18)) * ((hxMod(l_n, 8) != 0) ? 0.7 : 1));
if ((l_q__5 > l_best)) { { (l_best = l_q__5);
(this.cols = 8); } } } }
dynamic l_rows = HxMath.ceil((l_n / this.cols));
(this.cw = kg_U.min((l_aw / this.cols), 170));
(this.chh = kg_U.min((l_ah / l_rows), (this.cw * 1.35)));
(this.bx = ((l_w - (this.cw * this.cols)) / 2));
(this.by = (l_tp + ((l_ah - (this.chh * l_rows)) / 2)));
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_c = hxGet(this.cards, l_i);
dynamic l_x = (this.bx + ((hxMod(l_i, this.cols) + 0.5) * this.cw));
dynamic l_y = (this.by + ((hxInt((l_i / this.cols)) + 0.5) * this.chh));
dynamic l_k = HxMath.cos((hxField(l_c, 'up') * 3.141592653589793));
dynamic l_s = HxMath.abs(l_k);
dynamic l_W = (this.cw - 8);
dynamic l_H = (this.chh - 8);
this.p.save();
this.p.move(l_x, l_y);
dynamic l_z = (1 + ((hxField(l_c, 'pop') > 0) ? (HxMath.sin(((hxField(l_c, 'pop') * 3.141592653589793) / 0.5)) * 0.08) : 0));
this.p.scale((kg_U.max(0.02, l_s) * l_z), l_z);
this.a.box(((-l_W) / 2), (((-l_H) / 2) + 4), l_W, l_H, 12, 1140850688);
if ((l_k > 0)) { { this.a.shade(((-l_W) / 2), ((-l_H) / 2), l_W, l_H, 12, (-10798452), (-13755822));
this.a.edge((((-l_W) / 2) + 5), (((-l_H) / 2) + 5), (l_W - 10), (l_H - 10), 9, (-856506034), 1.6);
this.cross(0, 0, (kg_U.min(l_W, l_H) * 0.3)); } } else { { this.a.box(((-l_W) / 2), ((-l_H) / 2), l_W, l_H, 12, ((hxField(l_c, 'done') == true) ? (-2231335) : (-1817)));
if ((hxField(l_c, 'done') == true)) { this.a.edge(((-l_W) / 2), ((-l_H) / 2), l_W, l_H, 12, (-9715879), 2.5); }
dynamic l_sp = HxStr.indexOf(hxField(l_c, 't'), ' ', null);
dynamic l_ic = ((l_sp > 0) ? HxStr.substr(hxField(l_c, 't'), 0, l_sp) : '');
dynamic l_t = ((l_sp > 0) ? HxStr.substr(hxField(l_c, 't'), (l_sp + 1), null) : hxField(l_c, 't'));
this.a.txt(l_ic, 0, ((-l_H) * 0.22), (kg_U.min(l_W, l_H) * 0.34), (-14016707), null, null, null);
dynamic l_sz = kg_U.min(16, (l_W * 0.16));
dynamic l_hh = this.p.para(l_t, 0, 0, (l_W - 10), l_sz, (-14016707), true, 0, false);
while (((l_hh > (l_H * 0.52)) && (l_sz > 7))) { (l_sz = (l_sz - 0.8));
(l_hh = this.p.para(l_t, 0, 0, (l_W - 10), l_sz, (-14016707), true, 0, false)); }
this.p.para(l_t, (((-l_W) / 2) + 5), ((l_H * 0.22) - (l_hh / 2)), (l_W - 10), l_sz, (-14016707), true, 0, true); } }
this.p.restore(); } } }
  dynamic cross(dynamic l_x, dynamic l_y, dynamic l_r) { dynamic l_g = (-868018);
dynamic l_t = (l_r * 0.17);
this.a.box((l_x - (l_t / 2)), (l_y - l_r), l_t, (l_r * 2), 1, l_g);
this.a.box((l_x - (l_r * 0.32)), (l_y - (l_r * 0.74)), (l_r * 0.64), l_t, 1, l_g);
this.a.box((l_x - (l_r * 0.62)), (l_y - (l_r * 0.4)), (l_r * 1.24), l_t, 1, l_g);
this.a.poly(<dynamic>[(l_x - (l_r * 0.4)), (l_y + (l_r * 0.28)), (l_x + (l_r * 0.4)), (l_y + (l_r * 0.56)), (l_x + (l_r * 0.4)), ((l_y + (l_r * 0.56)) + l_t), (l_x - (l_r * 0.4)), ((l_y + (l_r * 0.28)) + l_t)], l_g); }
  dynamic down(dynamic l_x, dynamic l_y) { dynamic l_gthis = this;
if (((this.wait > 0) || (this.ended == true))) { return null; }
dynamic l_c = HxMath.floor(((l_x - this.bx) / this.cw));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.chh));
dynamic l_i = ((l_r * this.cols) + l_c);
if (((((l_c < 0) || (l_c >= this.cols)) || (l_r < 0)) || (l_i >= this.cards.length))) { return null; }
dynamic l_k = hxGet(this.cards, l_i);
if (((hxField(l_k, 'done') == true) || (hxField(l_k, 'want') == 1))) { return null; }
(hxPut(l_k, 'want', 1));
HxArr.push(this.open, l_i);
this.a.sound('flip', null);
if ((this.open.length < 2)) { return null; }
hxPost(this.moves, this.moves = this.moves + 1);
dynamic l_o = hxGet(this.cards, hxGet(this.open, 0));
if ((hxField(l_o, 'id') == hxField(l_k, 'id'))) { { (hxPut(l_o, 'done', true));
(hxPut(l_k, 'done', true));
(this.open = <dynamic>[]);
hxPost(this.found, this.found = this.found + 1);
this.a.after(0.3, () { (hxPut(l_o, 'pop', 0.5));
(hxPut(l_k, 'pop', 0.5));
l_gthis.a.sound('good', null); });
if (((this.found * 2) == this.cards.length)) { { dynamic l_mv = this.moves;
this.finish(null, hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Well done!', null), ' '), this.a.T('Moves: {0}', <dynamic>[l_mv])), ' · '), kg_U.clock(this.clockT)), this.bestLine(l_mv, true, (dynamic l_x__1) { return hxAdd('', hxInt(l_x__1)); })); } } } } else { (this.wait = 1.15); } }
  void nw_kg_Memory(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_WhoAmI extends kg_Puzzle {
  static dynamic N = 8;
  dynamic rs;
  dynamic i = 0;
  dynamic shown = 1;
  dynamic score = 0;
  dynamic an;
  dynamic got = (-1);
  dynamic make() { dynamic l_l = kg_Bank.riddles(this.a);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_r = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_r, 'level') == 'hard')) { HxArr.push(l_g, l_r); } } }
dynamic l_h = l_g;
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_r__1 = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_r__1, 'level') != 'hard')) { HxArr.push(l_g__2, l_r__1); } } }
dynamic l_e = l_g__2;
return HxArr.slice(kg_U.shuffle((((this.a.level == 'hard') && (l_h.length >= 8)) ? l_h : ((this.a.level == 'easy') ? l_e : l_l))), 0, 8); }
  dynamic ready() { (this.rs = this.ch);
this.next(); }
  dynamic next() { dynamic l_r = hxGet(this.rs, this.i);
(this.shown = 1);
(this.got = (-1));
(this.an = kg_U.shuffle(<dynamic>[this.a.T(hxField(l_r, 'answer'), null), this.a.T(hxField(l_r, 'wrong1'), null), this.a.T(hxField(l_r, 'wrong2'), null)])); }
  dynamic help() { return this.a.T('Read the clues and guess the Bible person', null); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-11640920), (-14998704));
dynamic l_tp = this.head(hxAdd(hxAdd(hxAdd(hxAdd((this.i + 1), ' / '), this.rs.length), ' · ⭐ '), this.score), l_w, null);
dynamic l_r = hxGet(this.rs, this.i);
dynamic l_cl = hxField(l_r, 'clues');
dynamic l_bw = kg_U.min((l_w - 24), 640);
dynamic l_x = ((l_w - l_bw) / 2);
dynamic l_wide = (l_w > l_h);
dynamic l_low = ((l_wide == true) ? 120.0 : 250.0);
dynamic l_room = (((l_h - l_tp) - this.a.bottom) - l_low);
dynamic l_n = l_cl.length;
dynamic l_rh = kg_U.min(110, ((l_room - 10) / l_n));
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_y = ((l_tp + 4) + (l_k * l_rh));
dynamic l_on = (l_k < this.shown);
this.a.box(l_x, (l_y + 4), l_bw, (l_rh - 10), 16, 855638016);
this.a.box(l_x, l_y, l_bw, (l_rh - 10), 16, ((l_on == true) ? (-1817) : 872415231));
if ((l_on == true)) { { dynamic l_s = this.a.T(hxGet(l_cl, l_k), null);
dynamic l_sz = 19.0;
dynamic l_ph = this.p.para(l_s, 0, 0, (l_bw - 70), l_sz, (-14016707), true, 0, false);
while (((l_ph > (l_rh - 18)) && (l_sz > 10))) { (l_sz = l_sz - 1);
(l_ph = this.p.para(l_s, 0, 0, (l_bw - 70), l_sz, (-14016707), true, 0, false)); }
this.a.txt('❓', ((this.a.rtl == true) ? ((l_x + l_bw) - 26) : (l_x + 26)), ((l_y + (l_rh / 2)) - 5), 22, (-14016707), null, null, null);
this.p.para(l_s, (l_x + 35), (l_y + (((l_rh - 10) - l_ph) / 2)), (l_bw - 70), l_sz, (-14016707), true, 0, true); } } else { this.a.txt('?', (l_x + (l_bw / 2)), ((l_y + (l_rh / 2)) - 5), 24, (-1996488705), true, null, null); } } }
dynamic l_y__1 = (((l_h - this.a.bottom) - l_low) + 4);
if (((this.shown < l_n) && (this.got < 0))) { this.a.btn(hxAdd('➕ ', this.a.T('Another clue', null)), ((l_w / 2) - 110), l_y__1, 220, 40, () { hxPost(l_gthis.shown, l_gthis.shown = l_gthis.shown + 1);
l_gthis.a.sound('flip', null); }, false, null); }
(l_y__1 = (l_y__1 + 50));
dynamic l_c3 = ((l_wide == true) ? 3 : 1);
dynamic l_u = ((l_bw - ((l_c3 - 1) * 10)) / l_c3);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 3)) { dynamic l_k__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_bx = (l_x + (hxMod(l_k__1, l_c3) * (l_u + 10)));
dynamic l_by = (l_y__1 + (hxInt((l_k__1 / l_c3)) * 64));
dynamic l_ok = (hxGet(this.an, l_k__1) == this.a.T(hxField(l_r, 'answer'), null));
dynamic l_q = l_k__1;
this.a.box(l_bx, (l_by + 3), l_u, 54, 14, 1073741824);
this.a.box(l_bx, l_by, l_u, 54, 14, (() { if ((this.got >= 0)) { { 
return ((l_ok == true) ? (-9715879) : ((l_k__1 == this.got) ? (-1733769) : (-2567964))); } } else { return (-8054); } })());
this.a.txt(hxGet(this.an, l_k__1), (l_bx + (l_u / 2)), (l_by + 27), 19, (((this.got >= 0) && (l_ok == true)) ? (-1) : (-14016707)), true, 0, (l_u - 20));
if ((this.got < 0)) { this.a.spot(l_bx, l_by, l_u, 54, () { l_gthis.answer(l_q); }); } } } }
  dynamic answer(dynamic l_k) { dynamic l_gthis = this;
if (((this.got >= 0) || (this.ended == true))) { return null; }
(this.got = l_k);
dynamic l_r = hxGet(this.rs, this.i);
dynamic l_ok = (hxGet(this.an, l_k) == this.a.T(hxField(l_r, 'answer'), null));
if ((l_ok == true)) { (this.score = (this.score + kg_U.clampI((4 - this.shown), 1, 3))); }
this.a.sound(((l_ok == true) ? 'good' : 'miss'), null);
dynamic l_c = hxField(l_r, 'clues');
(this.shown = l_c.length);
this.a.after(((l_ok == true) ? 1.3 : 2.1), () { if (((l_gthis.i + 1) >= l_gthis.rs.length)) { { dynamic l_mx = (l_gthis.rs.length * 3);
if (((l_gthis.score * 2) >= l_mx)) { l_gthis.finish(null, hxAdd(hxAdd(hxAdd('⭐ ', l_gthis.score), ' / '), l_mx), l_gthis.bestLine(l_gthis.score, false, (dynamic l_x) { return hxAdd('⭐ ', hxInt(l_x)); })); } else { { (l_gthis.ended = true);
l_gthis.a.lost(hxAdd(hxAdd(hxAdd('⭐ ', l_gthis.score), ' / '), l_mx), null, null); } } } } else { { hxPost(l_gthis.i, l_gthis.i = l_gthis.i + 1);
l_gthis.next(); } } }); }
  void nw_kg_WhoAmI(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Icons extends kg_Puzzle {
  dynamic S;
  dynamic i = 0;
  dynamic score = 0;
  dynamic learn = true;
  dynamic k = 0;
  dynamic q;
  dynamic parts;
  dynamic about = '';
  dynamic qs;
  dynamic make() { return 1; }
  dynamic ready() { (this.S = hxField(kg_Bank.extra(this.a), 'saints')); }
  dynamic help() { return this.a.T('In icons, saints are often painted with objects that tell us who they are. Learn them, then try the Detective test!', null); }
  dynamic begin() { (this.learn = false);
(this.qs = HxArr.slice(kg_U.shuffle(this.S), 0, 8));
(this.i = 0);
(this.score = 0);
(this.clockT = 0);
this.ask(); }
  dynamic sym(dynamic l_s) { return HxStr.split(this.a.T(hxField(l_s, 'symbols'), null), ' · '); }
  dynamic ask() { dynamic l_gthis = this;
dynamic l_s = hxGet(this.qs, this.i);
dynamic l_n = ((this.a.level == 'easy') ? 3 : 4);
dynamic l_o = <dynamic>[this.a.T(hxField(l_s, 'name'), null)];
{ dynamic l_g = 0;
dynamic l_g__1 = kg_U.shuffle(this.S);
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((l_x != l_s) && (l_o.length < l_n))) { HxArr.push(l_o, this.a.T(hxField(l_x, 'name'), null)); } } }
(this.parts = this.sym(l_s));
if ((this.a.level == 'hard')) { (this.parts = <dynamic>[kg_U.pick(this.parts)]); }
(this.about = '');
(this.q = (kg_Ask()..nw_kg_Ask(this.a, hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('In an icon you see:', null), '\n\n'), HxArr.join(this.parts, '\n')), '\n\n'), this.a.T('Which saint is it?', null)), l_o, 0, (dynamic l_ok) { if ((l_ok == true)) { hxPost(l_gthis.score, l_gthis.score = l_gthis.score + 1); }
if (((l_gthis.i + 1) >= l_gthis.qs.length)) { { if ((l_gthis.score >= 6)) { l_gthis.finish(null, hxAdd(hxAdd(hxAdd(hxAdd(l_gthis.a.T('Solved', null), ': '), l_gthis.score), ' / '), l_gthis.qs.length), null); } else { { (l_gthis.ended = true);
l_gthis.a.lost(hxAdd(hxAdd(hxAdd(hxAdd(l_gthis.a.T('Solved', null), ': '), l_gthis.score), ' / '), l_gthis.qs.length), null, null); } } } } else { { hxPost(l_gthis.i, l_gthis.i = l_gthis.i + 1);
l_gthis.ask(); } } }))); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.veil(l_w, l_h, (-6657249), (-12967416));
if (!(this.learn == true)) { { dynamic l_tp = this.head(hxAdd(hxAdd(hxAdd(hxAdd((this.i + 1), ' / '), this.qs.length), ' · ⭐ '), this.score), l_w, null);
dynamic l_bw = kg_U.min((l_w - 24), 680);
this.q.draw(((l_w - l_bw) / 2), (l_tp + 4), l_bw, (((l_h - l_tp) - this.a.bottom) - 20));
return null; } }
dynamic l_tp__1 = (this.a.top + 54);
this.a.txt(hxAdd('📖 ', this.a.T('Learn the symbols', null)), ((this.a.rtl == true) ? (l_w - 14) : 14), (this.a.top + 28), 18, (-1), true, ((this.a.rtl == true) ? 1 : (-1)), (l_w - 90));
dynamic l_s = hxGet(this.S, this.k);
dynamic l_bw__1 = kg_U.min((l_w - 24), 560);
dynamic l_x = ((l_w - l_bw__1) / 2);
dynamic l_hh = (((l_h - l_tp__1) - this.a.bottom) - 130);
this.a.box(l_x, (l_tp__1 + 6), l_bw__1, l_hh, 24, 1426063360);
this.a.shade(l_x, l_tp__1, l_bw__1, l_hh, 24, (-5722), (-1919410));
this.a.edge((l_x + 8), (l_tp__1 + 8), (l_bw__1 - 16), (l_hh - 16), 18, (-7710185), 2.5);
this.a.txt(this.a.T(hxField(l_s, 'name'), null), (l_w / 2), (l_tp__1 + 40), 25, (-11916792), true, 0, (l_bw__1 - 50));
dynamic l_y = (l_tp__1 + 76);
dynamic l_ps = this.sym(l_s);
dynamic l_ab = this.p.para(this.a.T(hxField(l_s, 'about'), null), 0, 0, (l_bw__1 - 60), 16, (-14016707), false, 0, false);
dynamic l_rh = kg_U.min(74, (((l_hh - 110) - l_ab) / l_ps.length));
{ dynamic l_g = 0;
while ((l_g < l_ps.length)) { dynamic l_t = hxGet(l_ps, l_g);
(l_g = l_g + 1);
dynamic l_z = HxStr.indexOf(l_t, ' ', null);
dynamic l_em = ((l_z > 0) ? HxStr.substr(l_t, 0, l_z) : '•');
dynamic l_tx = ((l_z > 0) ? HxStr.substr(l_t, (l_z + 1), null) : l_t);
this.a.box((l_x + 26), l_y, (l_bw__1 - 52), (l_rh - 8), 14, (-1426063361));
dynamic l_e = ((this.a.rtl == true) ? ((l_x + l_bw__1) - 60) : (l_x + 60));
this.a.txt(l_em, l_e, ((l_y + (l_rh / 2)) - 4), kg_U.min(34, (l_rh * 0.5)), (-14016707), null, null, null);
dynamic l_tw = (l_bw__1 - 140);
dynamic l_ph = this.p.para(l_tx, 0, 0, l_tw, 17, (-14016707), true, ((this.a.rtl == true) ? 1 : (-1)), false);
this.p.para(l_tx, ((this.a.rtl == true) ? (l_x + 30) : (l_x + 96)), (l_y + (((l_rh - 8) - l_ph) / 2)), l_tw, 17, (-14016707), true, ((this.a.rtl == true) ? 1 : (-1)), true);
(l_y = (l_y + l_rh)); } }
this.p.para(this.a.T(hxField(l_s, 'about'), null), (l_x + 30), (((l_tp__1 + l_hh) - l_ab) - 24), (l_bw__1 - 60), 16, (-11916792), false, 0, true);
(l_y = ((l_h - this.a.bottom) - 118));
this.a.btn('‹', l_x, l_y, 64, 48, () { l_gthis.turnTo(((l_gthis.a.rtl == true) ? 1 : (-1))); }, false, null);
this.a.txt(hxAdd(hxAdd((this.k + 1), ' / '), this.S.length), (l_w / 2), (l_y + 24), 16, (-1), true, null, null);
this.a.btn('›', ((l_x + l_bw__1) - 64), l_y, 64, 48, () { l_gthis.turnTo(((l_gthis.a.rtl == true) ? (-1) : 1)); }, false, null);
this.a.btn(hxAdd('🔍 ', this.a.T('Detective test', null)), l_x, (l_y + 58), l_bw__1, 50, this.begin, null, null); }
  dynamic turnTo(dynamic l_d) { (this.k = hxMod(((this.k + l_d) + this.S.length), this.S.length));
this.a.sound('flip', null); }
  dynamic sx = 0.0;
  dynamic down(dynamic l_x, dynamic l_y) { (this.sx = l_x); }
  dynamic up(dynamic l_x, dynamic l_y) { if (((this.learn == true) && (HxMath.abs((l_x - this.sx)) > 50))) { this.turnTo((((l_x < this.sx) != this.a.rtl) ? 1 : (-1))); } }
  dynamic key(dynamic l_k) { if (((this.learn == true) && (l_k == 'ArrowRight'))) { this.turnTo(((this.a.rtl == true) ? (-1) : 1)); } else { if (((this.learn == true) && (l_k == 'ArrowLeft'))) { this.turnTo(((this.a.rtl == true) ? 1 : (-1))); } else { return false; } }
return true; }
  void nw_kg_Icons(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_Race extends kg_Game {
  static dynamic ms(dynamic l_f) { return l_f; }
  static dynamic less(dynamic l_x, dynamic l_y) { dynamic l_a = hxField(l_x, 'ms');
dynamic l_b = hxField(l_y, 'ms');
if ((l_a < l_b)) { return 1; } else { if ((l_a > l_b)) { return (-1); } else { return 0; } } }
  static dynamic time(dynamic l_r) { dynamic l_m = hxField(l_r, 'ms');
return kg_U.clock((l_m / 1000)); }
  static dynamic of(dynamic l_a, dynamic l_id) { { final s_3 = l_id; if (s_3 == 'seekrace') { return (kg_Race()..nw_kg_Race(l_a, l_id, kg_Texts.about.get(l_id), (dynamic l_c, dynamic l_d) { return (kg_Seek()..nw_kg_Seek(l_a, l_c, l_d)); }, kg_Race.less, kg_Race.time)); } else if (s_3 == 'sudokurace') { return (kg_Race()..nw_kg_Race(l_a, l_id, kg_Texts.about.get(l_id), (dynamic l_c__1, dynamic l_d__1) { if ((l_a.level == 'ultra')) { (l_a.level = 'hard'); }
return (kg_MadeSudoku()..nw_kg_MadeSudoku(l_a, l_c__1, l_d__1)); }, kg_Race.less, (dynamic l_r) { return hxAdd(kg_Race.time(l_r), ((hxField(l_r, 'hints') > 0) ? hxAdd(hxAdd(' (', HxStd.string(hxField(l_r, 'hints'))), ' × 💡)') : '')); })); } else if (s_3 == 'verserace') { return (kg_Race()..nw_kg_Race(l_a, l_id, kg_Texts.about.get(l_id), (dynamic l_c__2, dynamic l_d__2) { return (kg_VerseB()..nw_kg_VerseB(l_a, l_c__2, ((l_d__2 == null) ? (dynamic l_p_) {  } : l_d__2))); }, kg_Race.less, (dynamic l_r__1) { return hxAdd(kg_Race.time(l_r__1), ((hxField(l_r__1, 'wrong') > 0) ? hxAdd(hxAdd(hxAdd(hxAdd(' (', HxStd.string(hxField(l_r__1, 'wrong'))), ' × '), l_a.T('wrong word', null)), ')') : '')); })); } else if (s_3 == 'xwrace') { return (kg_Race()..nw_kg_Race(l_a, l_id, kg_Texts.about.get(l_id), (dynamic l_c__3, dynamic l_d__3) { return (kg_Cross()..nw_kg_Cross(l_a, l_c__3, l_d__3)); }, kg_Race.less, (dynamic l_r__2) { return hxAdd(kg_Race.time(l_r__2), ((hxField(l_r__2, 'hints') > 0) ? hxAdd(hxAdd(' (', HxStd.string(hxField(l_r__2, 'hints'))), ' × 💡)') : '')); })); } else { return (kg_Race()..nw_kg_Race(l_a, l_id, 'Find words in a grid of letters, alone or against a friend', (dynamic l_c__4, dynamic l_d__4) { return (kg_Hunt()..nw_kg_Hunt(l_a, l_c__4, l_d__4)); }, (dynamic l_x, dynamic l_y) { dynamic l_m = hxField(l_x, 'score');
dynamic l_n = hxField(l_y, 'score');
if ((l_m > l_n)) { return 1; } else { if ((l_m < l_n)) { return (-1); } else { return 0; } } }, (dynamic l_r__3) { dynamic l_w = hxField(l_r__3, 'words');
return hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('⭐ ', HxStd.string(hxField(l_r__3, 'score'))), ' · '), l_w.length), ' '), l_a.T('words', null)); })); } } }
  dynamic gid;
  dynamic mk;
  dynamic inner;
  dynamic better;
  dynamic line;
  dynamic net;
  dynamic sess;
  dynamic st;
  dynamic job;
  dynamic made;
  dynamic solo = false;
  dynamic who = '';
  dynamic about = '';
  dynamic start() { this.setup(); }
  dynamic setup() { dynamic l_gthis = this;
(this.inner = null);
this.net.stop();
(this.over = true);
this.a.show(hxField(this.a.def, 'icon'), this.a.T(hxField(this.a.def, 'name'), null), this.a.T(this.about, null), <dynamic>[<String, dynamic>{'t': hxAdd('👥 ', this.a.T('2 players, one phone', null)), 'f': () { l_gthis.prepare((dynamic l_c) { l_gthis.local(l_c, 0, <dynamic>[]); }); }, 'main': true}, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': () { l_gthis.prepare((dynamic l_c__1) { l_gthis.net.choose(l_gthis.gid, () { return <String, dynamic>{'ch': l_c__1, 'res': <String, dynamic>{}, 'n': 1}; }, (dynamic l_s, dynamic l_d) { (l_gthis.sess = l_s);
l_gthis.online(l_d); }, l_gthis.setup); }); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic prepare(dynamic l_f) { dynamic l_gthis = this;
this.a.show('⏳', this.a.T('Preparing the challenge…', null), '', <dynamic>[], null, null);
(this.made = null);
dynamic l_m = this.mk(null, null);
(this.job = (kg_Job()..nw_kg_Job(() { (l_gthis.made = l_m.make()); })));
this.p.job(this.job);
(this.after = l_f); }
  dynamic after;
  dynamic idle(dynamic l_dt) { this.net.step(l_dt);
if (((this.job != null) && (this.job.done == true))) { { (this.job = null);
this.a.shut();
this.after(this.made); } } }
  dynamic step(dynamic l_dt) { if ((this.inner != null)) { return this.inner.step(l_dt); } else { return (this.job != null); } }
  dynamic play(dynamic l_c, dynamic l_done) { dynamic l_gthis = this;
this.a.shut();
(this.over = false);
(this.inner = this.mk(l_c, (dynamic l_r) { (l_gthis.over = true);
l_done(l_r); }));
(this.inner.id = this.gid);
this.inner.start();
this.inner.size(this.a.w, this.a.h); }
  dynamic local(dynamic l_c, dynamic l_k, dynamic l_res) { dynamic l_gthis = this;
(this.inner = null);
this.a.show(((l_k == 0) ? '1️⃣' : '2️⃣'), this.a.T(((l_k == 0) ? 'Player 1' : 'Player 2'), null), this.a.T(((l_k == 0) ? 'Player 1 plays first. Player 2, don’t look!' : 'Pass the phone to Player 2: the same challenge.'), null), <dynamic>[<String, dynamic>{'t': this.a.T('I am ready', null), 'f': () { l_gthis.play(l_c, (dynamic l_r) { HxArr.push(l_res, l_r);
if ((l_k == 0)) { l_gthis.local(l_c, 1, l_res); } else { l_gthis.end(hxGet(l_res, 0), hxGet(l_res, 1), <dynamic>[l_gthis.a.T('Player 1', null), l_gthis.a.T('Player 2', null)], l_gthis.setup, false); } }); }, 'main': true}], null, null); }
  dynamic end(dynamic l_x, dynamic l_y, dynamic l_n, dynamic l_again, dynamic l_mine) { (this.inner = null);
dynamic l_b = this.better(l_x, l_y);
dynamic l_t = ((l_b == 0) ? this.a.T('A draw! Well played.', null) : ((l_mine == true) ? this.a.T(((l_b > 0) ? 'You won the game!' : 'Your friend won this time. Well played!'), null) : hxAdd(hxAdd(((l_b > 0) ? hxGet(l_n, 0) : hxGet(l_n, 1)), ' '), this.a.T('wins the game!', null))));
if (!((l_mine == true) && (l_b < 0))) { { this.a.confetti();
this.a.sound('success', null); } } else { this.a.sound('good', null); }
dynamic l_tmp = this.a;
dynamic l_tmp__1 = hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxGet(l_n, 0), ': '), this.line(l_x)), '\n'), hxGet(l_n, 1)), ': '), this.line(l_y));
dynamic l_tmp__2 = <String, dynamic>{'t': this.a.T('Play again', null), 'f': l_again, 'main': true};
l_tmp.show(((l_b == 0) ? '🤝' : (((l_mine == true) && (l_b < 0)) ? '🙂' : '🎉')), l_t, l_tmp__1, <dynamic>[l_tmp__2, <String, dynamic>{'t': this.a.T('Choose again', null), 'f': this.setup, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.setup, null); }
  dynamic res(dynamic l_k) { return kg_Net.at(hxField(this.st, 'res'), l_k); }
  dynamic online(dynamic l_d) { dynamic l_gthis = this;
(this.st = hxField(l_d, 'state'));
this.net.watch(this.sess, (dynamic l_x, dynamic l_same) { if ((l_x == null)) { { l_gthis.a.say(l_gthis.a.T('This online game has ended.', null), 5);
return null; } }
if ((l_same == true)) { return null; }
dynamic l_on = hxField(l_gthis.st, 'n');
dynamic l_nn = hxField(hxField(l_x, 'state'), 'n');
dynamic l_had = (l_gthis.res(hxField(l_gthis.sess, 'seat')) != null);
(l_gthis.st = hxField(l_x, 'state'));
if (((l_on != l_nn) || (l_had == true))) { l_gthis.turn(); } });
this.turn(); }
  dynamic turn() { dynamic l_gthis = this;
dynamic l_me = this.res(hxField(this.sess, 'seat'));
dynamic l_him = this.res((1 - hxField(this.sess, 'seat')));
(this.inner = null);
if ((l_me == null)) { { this.a.show('🌐', kg_Net.two(hxField(this.sess, 'code')), this.a.T('Your friend gets the same challenge. Play when you are ready; the results are compared when you have both played.', null), <dynamic>[<String, dynamic>{'t': hxAdd('▶ ', this.a.T('Start', null)), 'f': () { l_gthis.play(hxField(l_gthis.st, 'ch'), (dynamic l_r) { l_gthis.a.show('🌐', l_gthis.a.T('One moment…', null), '', <dynamic>[], null, null);
l_gthis.net.update(l_gthis.sess, ([dynamic l_c]) { if ((l_c == null)) { (l_c = l_gthis.st); }
(hxPut(l_c, 'res', kg_Net.named(hxField(l_c, 'res'))));
HxReflect.setField(hxField(l_c, 'res'), hxAdd('', hxField(l_gthis.sess, 'seat')), l_r);
return l_c; }, (dynamic l_x) { (l_gthis.st = hxField(l_x, 'state'));
l_gthis.turn(); }, (dynamic l_w) { l_gthis.a.show('🌐', l_w, '', <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Choose again', null), 'f': l_gthis.setup, 'main': true}], null, null); }, null); }); }, 'main': true}, <String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share(l_gthis.gid, hxField(l_gthis.sess, 'code')); }, 'main': false}], this.setup, null);
return null; } }
if ((l_him == null)) { { this.a.show('⏳', this.line(l_me), this.a.T('Waiting for your friend to play the same challenge…', null), <dynamic>[<String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share(l_gthis.gid, hxField(l_gthis.sess, 'code')); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.setup, null);
return null; } }
this.end(l_me, l_him, <dynamic>[this.a.T('You', null), this.net.friend()], () { l_gthis.net.stop();
l_gthis.prepare((dynamic l_c__1) { dynamic l_n = ((hxField(l_gthis.st, 'n') == null) ? 1 : hxField(l_gthis.st, 'n'));
dynamic l_w__1 = <String, dynamic>{'ch': l_c__1, 'res': <String, dynamic>{}, 'n': (l_n + 1)};
l_gthis.net.put(l_gthis.sess, l_w__1, () { l_gthis.online(<String, dynamic>{'state': l_w__1}); }, (dynamic l_d) { l_gthis.online(l_d); }, (dynamic l_x__1) { l_gthis.a.say(l_x__1, null); }); }); }, true); }
  dynamic leave() { this.net.stop();
if ((this.inner != null)) { this.inner.leave(); } }
  dynamic draw(dynamic l_w, dynamic l_h) { if ((this.inner != null)) { this.inner.draw(l_w, l_h); } else { this.a.shade(0, 0, l_w, l_h, 0, (-12901272), (-15002576)); } }
  dynamic down(dynamic l_x, dynamic l_y) { if ((this.inner != null)) { this.inner.down(l_x, l_y); } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.inner != null)) { this.inner.move(l_x, l_y); } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((this.inner != null)) { this.inner.up(l_x, l_y); } }
  dynamic key(dynamic l_k) { if ((this.inner != null)) { return this.inner.key(l_k); } else { return false; } }
  dynamic size(dynamic l_w, dynamic l_h) { if ((this.inner != null)) { this.inner.size(l_w, l_h); } }
  dynamic help() { if ((this.inner != null)) { return this.inner.help(); } else { return this.a.T(this.about, null); } }
  dynamic menu() { if ((this.inner != null)) { return this.inner.menu(); } else { return <dynamic>[]; } }
  void nw_kg_Race(dynamic l_a, dynamic l_id, dynamic l_about, dynamic l_mk, dynamic l_better, dynamic l_line) { nw_kg_Game(l_a);
(this.gid = l_id);
(this.about = l_about);
(this.mk = l_mk);
(this.better = l_better);
(this.line = l_line);
(this.net = (kg_Net()..nw_kg_Net(l_a))); }
}
class kg_HuntG extends kg_Race {
  dynamic setup() { dynamic l_gthis = this;
super.setup();
HxArr.unshift(hxField(this.a.card, 'btns'), <String, dynamic>{'t': hxAdd('🙂 ', this.a.T('Just me', null)), 'f': () { l_gthis.a.shut();
(l_gthis.over = false);
(l_gthis.inner = (kg_Hunt()..nw_kg_Hunt(l_gthis.a, null, null)));
(l_gthis.inner.id = 'hunt');
l_gthis.inner.start(); }, 'main': true});
(hxPut(hxGet(hxField(this.a.card, 'btns'), 1), 'main', false)); }
  void nw_kg_HuntG(dynamic l_a) { dynamic l_r = kg_Race.of(l_a, 'hunt');
nw_kg_Race(l_a, 'hunt', 'Find as many words as you can in the grid before the time runs out: join letters that touch, across, up and down or slanting.', (dynamic l_c, dynamic l_d) { return (kg_Hunt()..nw_kg_Hunt(l_a, l_c, l_d)); }, l_r.better, l_r.line); }
}
class kg_Texts {
  static dynamic about = (() { { dynamic l_g = HxStringMap();
l_g.set('chess', 'Chess: the side of good against the side of evil');
l_g.set('ttt', 'Three in a row: play the computer or a friend');
l_g.set('c4', 'Four in a row: drop your loaves or fishes into the baskets. The first to make a line of four, across, up or slanting, wins.');
l_g.set('checkers', 'Move your pieces forward on the dark squares, jump over the other side’s pieces to take them, and reach the far side to be crowned king.');
l_g.set('mancala', 'An old game of the lands of the Bible, played with seeds. Sow your seeds round the board and gather the most in your store.');
l_g.set('morris', 'One of the oldest board games in the world, played in the times of the Bible. Make rows of three to take the other player’s pieces.');
l_g.set('tavli', 'The board game loved in Greek, Arab and Russian homes: race your fifteen checkers round the board and bear them off first.');
l_g.set('verserace', 'The same memory verses for both players: put the words back in order. The fastest wins; a wrong word costs two seconds.');
l_g.set('seekrace', 'The same grid of hidden Bible words for both players. Find them all: the fastest wins.');
l_g.set('sudokurace', 'The same Sudoku for both players. Solve it: the fastest wins. A hint adds 30 seconds.');
l_g.set('xwrace', 'The same crossword for both players. Fill it in: the fastest wins. A revealed letter adds 20 seconds.');
return l_g; } })();
  static dynamic rules = (() { { dynamic l_g = HxStringMap();
l_g.set('ttt', 'Three in a row: play the computer or a friend');
l_g.set('c4', 'Tap a column to drop your piece; it falls to the lowest free place. Make a line of four of your own pieces across, up and down, or slanting. If the board fills up first, it is a draw.');
l_g.set('checkers', 'Pieces move one square forward, slanting. To take, jump over an enemy piece to the empty square behind it; if you can take, you must, and you keep jumping while you can. A piece that reaches the far row becomes a king and may move backwards too. You win when the other side cannot move.');
l_g.set('mancala', 'Tap one of your pits: its seeds are sown one by one into the next pits, your store included (not the other player’s store). If the last seed lands in your store, you play again. If it lands in an empty pit on your side, you take it and all the seeds in the pit opposite. When one side has no seeds left, the game ends; the most seeds in the store wins.');
l_g.set('morris', 'First, take turns placing your nine pieces on the points. Then move a piece along a line to a free point next to it. Three of your pieces in a row along a line is a mill: then take one of the other player’s pieces (not one in a mill, unless all are). With only three pieces left, you may jump to any free point. You win when the other player has only two pieces, or cannot move.');
l_g.set('tavli', 'Roll the dice and move your checkers forward by the numbers shown, one checker per die (a double plays four times). You may not land on a point with two or more of the other side’s checkers; landing on a single one sends it to the bar, and it must come in again before anything else moves. When all your checkers are in your home (the last six points), bear them off. Use as many dice as you can. The first to bear off all fifteen wins.');
return l_g; } })();
}
class kg_U {
  static dynamic PI = 3.141592653589793;
  static dynamic TAU = 6.283185307179586;
  static dynamic seed = 0;
  static dynamic setSeed(dynamic l_s) { (kg_U.seed = l_s); }
  static dynamic mix(dynamic l_s) { (l_s = (l_s + 1831565813));
dynamic l_t = ((l_s ^ ((l_s & 0xffffffff) >> 15)) * (1 | l_s));
(l_t = ((l_t + ((l_t ^ ((l_t & 0xffffffff) >> 7)) * (61 | l_t))) ^ l_t));
return <dynamic>[l_s, (l_t ^ ((l_t & 0xffffffff) >> 14))]; }
  static dynamic un(dynamic l_v) { dynamic l_f = l_v;
return (((l_f < 0) ? (l_f + 4294967296.0) : l_f) / 4294967296.0); }
  static dynamic rng(dynamic l_s0) { dynamic l_s = <dynamic>[l_s0];
return () { dynamic l_m = kg_U.mix(hxGet(l_s, 0));
(hxSet(l_s, 0, hxGet(l_m, 0)));
dynamic l_f = hxGet(l_m, 1);
return (((l_f < 0) ? (l_f + 4294967296.0) : l_f) / 4294967296.0); }; }
  static dynamic rnd() { if ((kg_U.seed != 0)) { { dynamic l_m = kg_U.mix(kg_U.seed);
(kg_U.seed = hxGet(l_m, 0));
dynamic l_f = hxGet(l_m, 1);
return (((l_f < 0) ? (l_f + 4294967296.0) : l_f) / 4294967296.0); } }
return HxMath.random(); }
  static dynamic between(dynamic l_a, dynamic l_b) { return (l_a + (kg_U.rnd() * (l_b - l_a))); }
  static dynamic ri(dynamic l_a, dynamic l_b) { return (l_a + hxInt((kg_U.rnd() * ((l_b - l_a) + 1)))); }
  static dynamic pick(dynamic l_a) { return hxGet(l_a, hxInt((kg_U.rnd() * l_a.length))); }
  static dynamic shuffle(dynamic l_a) { dynamic l_o = HxArr.copy(l_a);
dynamic l_i = (l_o.length - 1);
while ((l_i > 0)) { dynamic l_j = hxInt((kg_U.rnd() * (l_i + 1)));
dynamic l_t = hxGet(l_o, l_i);
(hxSet(l_o, l_i, hxGet(l_o, l_j)));
(hxSet(l_o, l_j, l_t));
(l_i = l_i - 1); }
return l_o; }
  static dynamic clamp(dynamic l_v, dynamic l_a, dynamic l_b) { if ((l_v < l_a)) { return l_a; } else { if ((l_v > l_b)) { return l_b; } else { return l_v; } } }
  static dynamic clampI(dynamic l_v, dynamic l_a, dynamic l_b) { if ((l_v < l_a)) { return l_a; } else { if ((l_v > l_b)) { return l_b; } else { return l_v; } } }
  static dynamic hyp(dynamic l_x, dynamic l_y) { return HxMath.sqrt(((l_x * l_x) + (l_y * l_y))); }
  static dynamic min(dynamic l_a, dynamic l_b) { if ((l_a < l_b)) { return l_a; } else { return l_b; } }
  static dynamic max(dynamic l_a, dynamic l_b) { if ((l_a > l_b)) { return l_a; } else { return l_b; } }
  static dynamic al(dynamic l_c, dynamic l_a) { dynamic l_k = hxInt((kg_U.clamp(l_a, 0, 1) * 255));
return ((l_c & 16777215) | hxShl(l_k, 24)); }
  static dynamic mixC(dynamic l_a, dynamic l_b, dynamic l_k) { dynamic l_p; l_p = (dynamic l_s) { dynamic l_x = ((l_a >> l_s) & 255);
dynamic l_y = ((l_b >> l_s) & 255);
return (hxInt((l_x + ((l_y - l_x) * l_k))) & 255); };
return (((hxShl(l_p(24), 24) | hxShl(l_p(16), 16)) | hxShl(l_p(8), 8)) | l_p(0)); }
  static dynamic letters(dynamic l_s) { dynamic l_o = <dynamic>[];
dynamic l_it_offset = 0;
dynamic l_it_s = l_s;
dynamic l_join = false;
while ((l_it_offset < l_it_s.length)) { dynamic l_c = HxStringTools.unsafeCodeAt(l_it_s, hxPost(l_it_offset, l_it_offset = l_it_offset + 1));
dynamic l_mark = (((((((((l_c >= 768) && (l_c < 880)) || ((l_c >= 1611) && (l_c <= 1631))) || (l_c == 1648)) || (l_c == 8205)) || (l_c == 8204)) || (l_c == 65039)) || ((l_c >= 127995) && (l_c <= 127999))) || (((l_c >= 2304) && (l_c < 3456)) && (kg_U.isMark(l_c) == true)));
dynamic l_t = kg_U.chr(l_c);
if (((l_o.length > 0) && ((l_mark == true) || (l_join == true)))) { (hxSet(l_o, (l_o.length - 1), hxAdd(hxGet(l_o, (l_o.length - 1)), l_t))); } else { HxArr.push(l_o, l_t); }
(l_join = ((((l_c == 8205) || (l_c == 2381)) || (l_c == 2509)) || (l_c == 3405))); }
return l_o; }
  static dynamic isMark(dynamic l_c) { dynamic l_k = (l_c & 127);
if (!((((l_k <= 3) || (l_k == 60)) || ((l_k >= 62) && (l_k <= 77))) || (l_k == 87))) { { if ((l_k >= 98)) { return (l_k <= 99); } else { return false; } } } else { return true; } }
  static dynamic chr(dynamic l_c) { dynamic l_b = HxStringBuf();
if (((l_c > 65535) && ('😀'.length == 2))) { { (l_c = (l_c - 65536));
l_b.addChar((55296 + (l_c >> 10)));
l_b.addChar((56320 + (l_c & 1023))); } } else { l_b.addChar(l_c); }
return l_b.toString(); }
  static dynamic fill(dynamic l_s, dynamic l_a) { { dynamic l_g = 0;
dynamic l_g__1 = l_a.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
(l_s = HxStringTools.replace(l_s, hxAdd(hxAdd('{', l_i), '}'), HxStd.string(hxGet(l_a, l_i)))); } }
return l_s; }
  static dynamic clock(dynamic l_t) { dynamic l_s = hxInt(l_t);
return hxAdd(hxAdd(hxAdd(hxInt((l_s / 60)), ':'), ((hxMod(l_s, 60) < 10) ? '0' : '')), hxMod(l_s, 60)); }
}
class kg_MadeSudoku extends kg_Sudoku {
  dynamic make() { return kg_SudokuMaker.make(this.a.level); }
  void nw_kg_MadeSudoku(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Sudoku(l_a, l_ch, l_race); }
}
class kg_Hunt extends kg_Puzzle {
  static dynamic worth(dynamic l_w) { dynamic l_l = l_w.length;
if ((l_l <= 4)) { return 1; } else { if ((l_l == 5)) { return 2; } else { if ((l_l == 6)) { return 3; } else { if ((l_l == 7)) { return 5; } else { return 11; } } } } }
  dynamic b;
  dynamic n = 4;
  dynamic time = 180;
  dynamic all;
  dynamic found = <dynamic>[];
  dynamic score = 0;
  dynamic path = <dynamic>[];
  dynamic drag = false;
  dynamic moved = false;
  dynamic job;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic q = 0.0;
  dynamic note = '';
  dynamic noteT = 0.0;
  dynamic good = false;
  dynamic make() { return <String, dynamic>{'seed': kg_U.ri(1, 999999999), 'size': ((this.a.level == 'easy') ? 4 : 5), 'time': ((this.a.level == 'hard') ? 120 : 180)}; }
  dynamic ready() { dynamic l_gthis = this;
(this.n = hxField(this.ch, 'size'));
(this.time = hxField(this.ch, 'time'));
dynamic l_r = kg_U.rng(hxField(this.ch, 'seed'));
dynamic l_F = 'eeeeeeeeeeeeaaaaaaaaaiiiiiiiioooooooonnnnnnrrrrrrttttttllllssssuuuuddddgggbbccmmppffhhvvwwyykjxqz';
dynamic l_v = 0;
(this.b = <dynamic>[]);
{ dynamic l_g = 0;
dynamic l_g__1 = (this.n * this.n);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_c = HxStr.charAt(l_F, hxInt((l_r() * l_F.length)));
HxArr.push(this.b, l_c);
if ((HxStr.indexOf('aeiou', l_c, null) >= 0)) { (l_v = l_v + 1); } } }
dynamic l_need = HxMath.round(((this.n * this.n) * 0.35));
while ((l_v < l_need)) { dynamic l_k = hxInt((l_r() * this.b.length));
if ((HxStr.indexOf('aeiou', hxGet(this.b, l_k), null) < 0)) { { (hxSet(this.b, l_k, HxStr.charAt('aeiou', hxInt((l_r() * 5)))));
(l_v = l_v + 1); } } }
(this.job = (kg_Job()..nw_kg_Job(() { dynamic l_l = kg_Dict.all(l_gthis.a);
dynamic l_o = HxStringMap();
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = l_gthis.b;
while ((l_g__3 < l_g__4.length)) { dynamic l_i__1 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, false); } }
dynamic l_us = l_g__2;
dynamic l_go = <dynamic>[null];
(hxSet(l_go, 0, (dynamic l_i__2, dynamic l_w) { (l_w = hxAdd(l_w, ((hxGet(l_gthis.b, l_i__2) == 'q') ? 'qu' : hxGet(l_gthis.b, l_i__2))));
dynamic l_k__1 = kg_Dict.at(l_l, l_w);
if (((l_k__1 >= l_l.length) || (HxStr.indexOf(hxGet(l_l, l_k__1), l_w, null) != 0))) { return null; }
if (((hxGet(l_l, l_k__1) == l_w) && (l_w.length > 2))) { l_o.set(l_w, true); }
(hxSet(l_us, l_i__2, true));
{ dynamic l_g__5 = 0;
dynamic l_g__6 = l_gthis.b.length;
while ((l_g__5 < l_g__6)) { dynamic l_j = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
if ((!(hxGet(l_us, l_j) == true) && (l_gthis.near(l_i__2, l_j) == true))) { hxGet(l_go, 0)(l_j, l_w); } } }
(hxSet(l_us, l_i__2, false)); }));
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_gthis.b.length;
while ((l_g__7 < l_g__8)) { dynamic l_i__3 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
hxGet(l_go, 0)(l_i__3, ''); } }
dynamic l_g__9 = <dynamic>[];
{ dynamic l_w__1 = l_o.keys();
while ((hxField(l_w__1, 'hasNext')() == true)) { dynamic l_w__2 = hxField(l_w__1, 'next')();
HxArr.push(l_g__9, l_w__2); } }
(l_gthis.all = l_g__9); })));
this.p.job(this.job); }
  dynamic tile(dynamic l_i) { if ((hxGet(this.b, l_i) == 'q')) { return 'qu'; } else { return hxGet(this.b, l_i); } }
  dynamic near(dynamic l_i, dynamic l_j) { dynamic l_r = (hxInt((l_i / this.n)) - hxInt((l_j / this.n)));
dynamic l_c = (hxMod(l_i, this.n) - hxMod(l_j, this.n));
if (((((l_i != l_j) && (l_r >= (-1))) && (l_r <= 1)) && (l_c >= (-1)))) { return (l_c <= 1); } else { return false; } }
  dynamic help() { return this.a.T('Find as many words as you can in the grid before the time runs out: join letters that touch, across, up and down or slanting.', null); }
  dynamic step(dynamic l_dt) { if ((this.job != null)) { { if ((this.job.done == true)) { (this.job = null); }
return true; } }
if ((this.noteT > 0)) { (this.noteT = (this.noteT - l_dt)); }
dynamic l_m = super.step(l_dt);
if ((!(this.ended == true) && (this.clockT >= this.time))) { this.end(); } else { if ((((l_m == true) && ((this.time - this.clockT) < 10)) && !(this.ended == true))) { this.a.sound('tap', 0.5); } }
if (!(l_m == true)) { return (this.noteT > 0); } else { return true; } }
  dynamic end() { (this.path = <dynamic>[]);
this.a.sound('bell', null);
if ((this.race != null)) { { this.finish(<String, dynamic>{'score': this.score, 'words': this.found}, '', null);
return null; } }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.all;
while ((l_g__1 < l_g__2.length)) { dynamic l_w = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((HxArr.indexOf(this.found, l_w, null) < 0)) { HxArr.push(l_g, l_w); } } }
dynamic l_miss = l_g;
HxArr.sort(l_miss, (dynamic l_x, dynamic l_y) { return (l_y.length - l_x.length); });
dynamic l_t = hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('⭐ ', this.score), ' · '), this.found.length), ' / '), this.all.length), '\n'), this.bestLine(this.score, false, (dynamic l_x__1) { return hxAdd('⭐ ', hxInt(l_x__1)); })), '\n'), this.a.T('Some words you could have found', null)), ': '), HxStr.toUpperCase(HxArr.join(HxArr.slice(l_miss, 0, 10), ', ')));
if ((this.score >= ((this.n == 4) ? 15 : 25))) { this.finish(null, l_t, null); } else { { (this.ended = true);
this.a.lost(l_t, null, null); } } }
  dynamic draw(dynamic l_w, dynamic l_h) { this.veil(l_w, l_h, (-13795697), (-15781831));
if ((this.job != null)) { { this.a.txt(this.a.T('Opening the dictionary…', null), (l_w / 2), (l_h / 2), 18, (-1), true, 0, (l_w - 30));
return null; } }
dynamic l_left = kg_U.max(0, (this.time - this.clockT));
dynamic l_l = ((this.a.rtl == true) ? (l_w - 14) : 14.0);
dynamic l_tp = (this.a.top + 54);
this.a.txt(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('⏱ ', kg_U.clock(HxMath.ceil(l_left))), '   ⭐ '), this.score), '   🔎 '), this.found.length), ' / '), this.all.length), l_l, (this.a.top + 28), 17, ((l_left < 10) ? (-15704) : (-1)), true, ((this.a.rtl == true) ? 1 : (-1)), (l_w - 80));
dynamic l_wide = (l_w > l_h);
dynamic l_side = ((l_wide == true) ? (l_w * 0.32) : 0.0);
dynamic l_S = kg_U.min(((l_w - l_side) - 24), (((l_h - l_tp) - this.a.bottom) - ((l_wide == true) ? 60 : 190)));
(this.q = (l_S / this.n));
(this.bx = ((l_wide == true) ? (((l_w - l_side) - l_S) / 2) : ((l_w - l_S) / 2)));
(this.by = (l_tp + 46));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.path;
while ((l_g__1 < l_g__2.length)) { dynamic l_i = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, ((hxGet(this.b, l_i) == 'q') ? 'qu' : hxGet(this.b, l_i))); } }
dynamic l_wd = HxStr.toUpperCase(HxArr.join(l_g, ''));
this.a.box(this.bx, l_tp, l_S, 40, 12, 872415231);
if ((l_wd != '')) { this.a.txt(l_wd, (this.bx + (l_S / 2)), (l_tp + 20), 23, (-1), true, 0, (l_S - 12)); } else { if ((this.noteT > 0)) { this.a.txt(this.note, (this.bx + (l_S / 2)), (l_tp + 20), 18, ((this.good == true) ? (-868018) : (-15704)), true, 0, (l_S - 12)); } }
{ dynamic l_g__3 = 0;
dynamic l_g__4 = (this.path.length - 1);
while ((l_g__3 < l_g__4)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_x = hxGet(this.path, l_i__1);
dynamic l_y = hxGet(this.path, (l_i__1 + 1));
this.a.seg((this.bx + ((hxMod(l_x, this.n) + 0.5) * this.q)), (this.by + ((hxInt((l_x / this.n)) + 0.5) * this.q)), (this.bx + ((hxMod(l_y, this.n) + 0.5) * this.q)), (this.by + ((hxInt((l_y / this.n)) + 0.5) * this.q)), (-1426931378), (this.q * 0.22)); } }
{ dynamic l_g__5 = 0;
dynamic l_g__6 = (this.n * this.n);
while ((l_g__5 < l_g__6)) { dynamic l_i__2 = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_x__1 = (this.bx + (hxMod(l_i__2, this.n) * this.q));
dynamic l_y__1 = (this.by + (hxInt((l_i__2 / this.n)) * this.q));
dynamic l_on = (HxArr.indexOf(this.path, l_i__2, null) >= 0);
this.a.box((l_x__1 + 4), (l_y__1 + 8), (this.q - 8), (this.q - 8), (this.q * 0.2), 1426063360);
this.a.shade((l_x__1 + 4), (l_y__1 + 4), (this.q - 8), (this.q - 8), (this.q * 0.2), ((l_on == true) ? (-8054) : (-1298)), ((l_on == true) ? (-1198788) : (-1583436)));
this.a.txt(((hxGet(this.b, l_i__2) == 'q') ? 'Qu' : HxStr.toUpperCase(hxGet(this.b, l_i__2))), (l_x__1 + (this.q / 2)), (l_y__1 + (this.q / 2)), (this.q * 0.44), (-14016707), true, null, null); } }
dynamic l_x0 = ((l_wide == true) ? ((l_w - l_side) + 4) : 12.0);
dynamic l_y0 = ((l_wide == true) ? (l_tp + 4) : ((this.by + l_S) + 14));
dynamic l_ww = ((l_wide == true) ? (l_side - 16) : (l_w - 24));
dynamic l_x__2 = 0.0;
dynamic l_y__2 = 0.0;
dynamic l_k = this.found.length;
while (((l_k = l_k - 1) >= 0)) { dynamic l_s = HxStr.toUpperCase(hxGet(this.found, l_k));
dynamic l_tw = (this.p.width(l_s, 14, true) + 18);
if (((l_x__2 + l_tw) > l_ww)) { { (l_x__2 = 0);
(l_y__2 = (l_y__2 + 32));
if ((((l_y0 + l_y__2) + 28) > (l_h - this.a.bottom))) { break; } } }
this.a.box((l_x0 + l_x__2), (l_y0 + l_y__2), l_tw, 27, 10, 1157627903);
this.a.txt(l_s, ((l_x0 + l_x__2) + (l_tw / 2)), ((l_y0 + l_y__2) + 14), 14, (-1), true, null, null);
(l_x__2 = (l_x__2 + (l_tw + 6))); } }
  dynamic cell(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / this.q));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.q));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= this.n)) || (l_r >= this.n))) { return (-1); }
if ((kg_U.hyp(((l_x - this.bx) - ((l_c + 0.5) * this.q)), ((l_y - this.by) - ((l_r + 0.5) * this.q))) < (this.q * 0.43))) { return ((l_r * this.n) + l_c); } else { return (-1); } }
  dynamic add(dynamic l_i) { dynamic l_k = HxArr.indexOf(this.path, l_i, null);
if ((l_k >= 0)) { { if ((l_k == (this.path.length - 2))) { HxArr.pop(this.path); }
return null; } }
if (((this.path.length > 0) && !(this.near(hxGet(this.path, (this.path.length - 1)), l_i) == true))) { return null; }
HxArr.push(this.path, l_i);
this.a.sound('step', 0.6); }
  dynamic down(dynamic l_x, dynamic l_y) { if (((this.ended == true) || (this.job != null))) { return null; }
dynamic l_i = this.cell(l_x, l_y);
if ((l_i < 0)) { return null; }
(this.moved = false);
(this.drag = true);
if (((this.path.length > 1) && (hxGet(this.path, (this.path.length - 1)) == l_i))) { { this.send();
(this.drag = false);
return null; } }
if (((this.path.length > 0) && !(this.near(hxGet(this.path, (this.path.length - 1)), l_i) == true))) { (this.path = <dynamic>[]); }
this.add(l_i); }
  dynamic move(dynamic l_x, dynamic l_y) { if (!(this.drag == true)) { return null; }
dynamic l_i = this.cell(l_x, l_y);
if (((l_i >= 0) && (l_i != hxGet(this.path, (this.path.length - 1))))) { { (this.moved = true);
this.add(l_i); } } }
  dynamic up(dynamic l_x, dynamic l_y) { if ((((this.drag == true) && (this.moved == true)) && (this.path.length > 1))) { this.send(); }
(this.drag = false); }
  dynamic send() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.path;
while ((l_g__1 < l_g__2.length)) { dynamic l_i = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, ((hxGet(this.b, l_i) == 'q') ? 'qu' : hxGet(this.b, l_i))); } }
dynamic l_w = HxArr.join(l_g, '');
(this.path = <dynamic>[]);
if ((l_w.length < 3)) { return null; }
(this.noteT = 1.6);
(this.good = ((HxArr.indexOf(this.all, l_w, null) >= 0) && (HxArr.indexOf(this.found, l_w, null) < 0)));
if ((this.good == true)) { { HxArr.push(this.found, l_w);
(this.score = (this.score + kg_Hunt.worth(l_w)));
(this.note = hxAdd(hxAdd(hxAdd('✓ ', HxStr.toUpperCase(l_w)), ' +'), kg_Hunt.worth(l_w)));
this.a.sound('good', null); } } else { { (this.note = ((HxArr.indexOf(this.found, l_w, null) >= 0) ? hxAdd(hxAdd(this.a.T('Already found', null), ': '), HxStr.toUpperCase(l_w)) : hxAdd(hxAdd(HxStr.toUpperCase(l_w), ': '), this.a.T('not a word here', null))));
this.a.sound('miss', 0.7); } } }
  void nw_kg_Hunt(dynamic l_a, [dynamic l_ch, dynamic l_race]) { nw_kg_Puzzle(l_a, l_ch, l_race); }
}
class kg_TV extends kg_Duo {
  dynamic from = (-1);
  dynamic gm;
  dynamic gt = 0.0;
  dynamic gs = 0;
  dynamic roll = 0.0;
  dynamic faces = <dynamic>[1, 1];
  dynamic wide = false;
  dynamic auto = 0.0;
  dynamic size(dynamic l_w, dynamic l_h) { (this.wide = (l_w > l_h));
(this.ratio = ((this.wide == true) ? 1.5 : 0.74)); }
  dynamic wrap() { dynamic l_g = HxJsonParser(HxJsonPrinter.print(this.s, null, null)).doParse();
(hxPut(l_g, 'last', null));
return <String, dynamic>{'g': l_g, 'n': this.n, 'ss': this.ss, 'tally': this.tally}; }
  dynamic fresh() { (this.from = (-1)); }
  dynamic moved(dynamic l_was, dynamic l_m) { if ((hxField(l_m, 'd') == 0)) { { (this.roll = 0.8);
this.a.sound('dice', null); } } else { if ((hxField(l_m, 'd') > 0)) { { (this.gm = l_m);
(this.gt = 0);
(this.gs = hxField(l_was, 't'));
this.a.sound('card', null); } } else { (this.msg = this.a.T('No move is possible.', null)); } } }
  dynamic busy() { if ((this.gm == null)) { return (this.roll > 0); } else { return true; } }
  dynamic step(dynamic l_dt) { if ((this.roll > 0)) { { (this.roll = (this.roll - l_dt));
(this.faces = <dynamic>[(1 + hxInt((HxMath.random() * 6))), (1 + hxInt((HxMath.random() * 6)))]);
if ((this.roll <= 0)) { (this.faces = hxField(this.s, 'rolled')); }
super.step(l_dt);
return true; } }
if ((this.gm != null)) { { (this.gt = (this.gt + (l_dt * 3.6)));
if ((this.gt >= 1)) { (this.gm = null); }
super.step(l_dt);
return true; } }
if (((this.can() == true) && (hxField(this.s, 'r') == true))) { { dynamic l_l = this.r.legal(this.s);
if (((l_l.length == 1) && (hxField(hxGet(l_l, 0), 'd') < 0))) { { (this.auto = (this.auto + l_dt));
if ((this.auto > 1.1)) { { (this.auto = 0);
(this.msg = '');
this.play(hxGet(l_l, 0)); } }
return true; } } } }
(this.auto = 0);
return super.step(l_dt); }
  dynamic piece(dynamic l_x, dynamic l_cx, dynamic l_cy, dynamic l_r) { this.a.disc((l_cx + (l_r * 0.08)), (l_cy + (l_r * 0.16)), l_r, 1711276032);
this.p.begin();
this.p.arc(l_cx, l_cy, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, (l_cx - (l_r * 0.3)), (l_cy - (l_r * 0.4)), (l_r * 1.7), 0, ((l_x == 0) ? <dynamic>[(-526), (-2045812)] : <dynamic>[(-6926182), (-12380854)]), <dynamic>[0, 1], false);
this.a.ring(l_cx, l_cy, (l_r * 0.94), ((l_x == 0) ? (-5799123) : (-14022100)), (l_r * 0.1));
this.a.ring(l_cx, l_cy, (l_r * 0.55), ((l_x == 0) ? (-1429624740) : (-1429959992)), (l_r * 0.1)); }
  dynamic pt(dynamic l_i) { dynamic l_v = ((this.flip() == true) ? (23 - l_i) : l_i);
dynamic l_low = (l_v < 12);
dynamic l_c = ((l_low == true) ? (11 - l_v) : (l_v - 12));
dynamic l_u = (this.bw / 13.2);
dynamic l_x = (this.bx + (l_u * (((0.1 + l_c) + ((l_c > 5) ? 1 : 0)) + 0.5)));
return <dynamic>[l_x, ((l_low == true) ? (this.by + this.bh) : this.by), ((l_low == true) ? (-1) : 1)]; }
  dynamic at(dynamic l_i, dynamic l_k) { dynamic l_u = (this.bw / 13.2);
dynamic l_R = (l_u * 0.47);
if ((l_i == 100)) { return <dynamic>[(this.bx + (this.bw / 2)), ((this.by + (this.bh / 2)) + ((((hxField(this.s, 't') == ((this.flip() == true) ? 1 : 0)) ? 1 : (-1)) * l_R) * 2.4))]; }
if ((l_i == 200)) { return <dynamic>[(this.bx + (this.bw / 2)), ((this.gs == ((this.flip() == true) ? 1 : 0)) ? ((this.by + this.bh) + l_R) : (this.by - l_R))]; }
dynamic l_q = this.pt(l_i);
dynamic l_n = (kg_U.min(l_k, 4) * kg_U.min((l_R * 1.95), ((this.bh * 0.4) / 5)));
return <dynamic>[hxGet(l_q, 0), (hxGet(l_q, 1) + (hxGet(l_q, 2) * ((l_R + 3) + l_n)))]; }
  dynamic board(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
dynamic l_u = (l_w / 13.2);
dynamic l_R = (l_u * 0.47);
this.a.box((l_x - 10), (l_y - 6), (l_w + 20), (l_h + 22), 14, 1996488704);
this.a.shade((l_x - 10), (l_y - 10), (l_w + 20), (l_h + 20), 14, (-7710160), (-11850990));
this.a.shade(l_x, l_y, l_w, l_h, 4, (-1453149), (-2771075));
this.a.box(((l_x + (l_w / 2)) - (l_u * 0.55)), l_y, (l_u * 1.1), l_h, 0, (-9748194));
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_q = this.pt(l_i);
this.p.begin();
this.p.to((hxGet(l_q, 0) - (l_u * 0.47)), hxGet(l_q, 1));
this.p.line(hxGet(l_q, 0), (hxGet(l_q, 1) + ((hxGet(l_q, 2) * l_h) * 0.41)));
this.p.line((hxGet(l_q, 0) + (l_u * 0.47)), hxGet(l_q, 1));
this.p.close();
this.p.fill(((hxMod(l_i, 2) == 0) ? (-6270419) : (-12620964)), false); } }
dynamic l_ok = ((this.can() == true) && (hxField(this.s, 'r') == true));
dynamic l_L;
if ((l_ok == true)) { { dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.r.legal(this.s);
while ((l_g__2 < l_g__3.length)) { dynamic l_m = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxField(l_m, 'd') > 0)) { HxArr.push(l_g__1, l_m); } } }
(l_L = l_g__1); } } else { (l_L = <dynamic>[]); }
{ dynamic l_g__4 = 0;
while ((l_g__4 < 24)) { dynamic l_i__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_v = hxGet(hxField(this.s, 'b'), l_i__1);
dynamic l_n = ((l_v < 0) ? (-l_v) : l_v);
dynamic l_sd = ((l_v < 0) ? 1 : 0);
dynamic l_sh = l_n;
if (((this.gm != null) && (hxField(this.gm, 't') == l_i__1))) { (l_sh = l_sh - 1); }
{ dynamic l_g__5 = 0;
dynamic l_g__6 = ((l_sh > 5) ? 5 : l_sh);
while ((l_g__5 < l_g__6)) { dynamic l_k = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_c = this.at(l_i__1, l_k);
this.piece(l_sd, hxGet(l_c, 0), hxGet(l_c, 1), l_R); } }
if ((l_sh > 5)) { { dynamic l_c__1 = this.at(l_i__1, 4);
this.a.txt(hxAdd('', l_sh), hxGet(l_c__1, 0), hxGet(l_c__1, 1), (l_R * 0.95), ((l_sd == 0) ? (-14016707) : (-1)), true, null, null); } }
dynamic l_mk = false;
{ dynamic l_g__7 = 0;
while ((l_g__7 < l_L.length)) { dynamic l_m__1 = hxGet(l_L, l_g__7);
(l_g__7 = l_g__7 + 1);
if (((this.from < 0) && (hxField(l_m__1, 'f') == l_i__1))) { (l_mk = true); } } }
if ((l_mk == true)) { { dynamic l_c__2 = this.at(l_i__1, (l_n - 1));
this.a.ring(hxGet(l_c__2, 0), hxGet(l_c__2, 1), (l_R * 1.05), (-868018), 3); } }
if ((this.from == l_i__1)) { { dynamic l_c__3 = this.at(l_i__1, (l_n - 1));
this.a.ring(hxGet(l_c__3, 0), hxGet(l_c__3, 1), (l_R * 1.1), (-9699430), 3.5); } }
dynamic l_to = false;
{ dynamic l_g__8 = 0;
while ((l_g__8 < l_L.length)) { dynamic l_m__2 = hxGet(l_L, l_g__8);
(l_g__8 = l_g__8 + 1);
if ((((this.from >= 0) && (hxField(l_m__2, 'f') == this.from)) && (hxField(l_m__2, 't') == l_i__1))) { (l_to = true); } } }
if ((l_to == true)) { { dynamic l_c__4 = this.at(l_i__1, l_n);
this.a.disc(hxGet(l_c__4, 0), hxGet(l_c__4, 1), (l_R * 0.5), (-869364905)); } } } }
{ if ((hxGet(hxField(this.s, 'bar'), 0) > 0)) { { dynamic l_low = (0 == ((this.flip() == true) ? 1 : 0));
dynamic l_cy = ((l_y + (l_h / 2)) + ((((l_low == true) ? 1 : (-1)) * l_R) * 2.4));
this.piece(0, (l_x + (l_w / 2)), l_cy, l_R);
if ((hxGet(hxField(this.s, 'bar'), 0) > 1)) { this.a.txt(hxAdd('', hxGet(hxField(this.s, 'bar'), 0)), (l_x + (l_w / 2)), l_cy, l_R, (-14016707), true, null, null); }
if ((((0 == hxField(this.s, 't')) && (l_L.length > 0)) && (hxField(hxGet(l_L, 0), 'f') == 100))) { this.a.ring((l_x + (l_w / 2)), l_cy, (l_R * 1.1), ((this.from == 100) ? (-9699430) : (-868018)), 3); } } }
if ((hxGet(hxField(this.s, 'bar'), 1) > 0)) { { dynamic l_low__1 = (1 == ((this.flip() == true) ? 1 : 0));
dynamic l_cy__1 = ((l_y + (l_h / 2)) + ((((l_low__1 == true) ? 1 : (-1)) * l_R) * 2.4));
this.piece(1, (l_x + (l_w / 2)), l_cy__1, l_R);
if ((hxGet(hxField(this.s, 'bar'), 1) > 1)) { this.a.txt(hxAdd('', hxGet(hxField(this.s, 'bar'), 1)), (l_x + (l_w / 2)), l_cy__1, l_R, (-1), true, null, null); }
if ((((1 == hxField(this.s, 't')) && (l_L.length > 0)) && (hxField(hxGet(l_L, 0), 'f') == 100))) { this.a.ring((l_x + (l_w / 2)), l_cy__1, (l_R * 1.1), ((this.from == 100) ? (-9699430) : (-868018)), 3); } } } }
dynamic l_offs = false;
{ dynamic l_g__9 = 0;
while ((l_g__9 < l_L.length)) { dynamic l_m__3 = hxGet(l_L, l_g__9);
(l_g__9 = l_g__9 + 1);
if (((hxField(l_m__3, 'f') == this.from) && (hxField(l_m__3, 't') == 200))) { (l_offs = true); } } }
{ { dynamic l_low__2 = (0 == ((this.flip() == true) ? 1 : 0));
dynamic l_ox = ((this.wide == true) ? ((l_x + l_w) + 42) : ((l_x + l_w) - 62));
dynamic l_oy = ((this.wide == true) ? ((l_y + (l_h / 2)) + ((l_low__2 == true) ? 60 : (-60))) : ((l_low__2 == true) ? ((l_y + l_h) + 28) : (l_y - 28)));
if (((hxGet(hxField(this.s, 'off'), 0) > 0) || ((l_offs == true) && (0 == hxField(this.s, 't'))))) { { this.piece(0, l_ox, l_oy, 12);
this.a.txt(hxAdd('× ', hxGet(hxField(this.s, 'off'), 0)), (l_ox + 18), l_oy, 16, (-1), true, (-1), null);
if (((l_offs == true) && (0 == hxField(this.s, 't')))) { { this.a.ring(l_ox, l_oy, 17, (-9699430), 3);
this.a.spot((l_ox - 34), (l_oy - 26), 96, 52, () { l_gthis.hop(200); }); } } } } }
{ dynamic l_low__3 = (1 == ((this.flip() == true) ? 1 : 0));
dynamic l_ox__1 = ((this.wide == true) ? ((l_x + l_w) + 42) : ((l_x + l_w) - 62));
dynamic l_oy__1 = ((this.wide == true) ? ((l_y + (l_h / 2)) + ((l_low__3 == true) ? 60 : (-60))) : ((l_low__3 == true) ? ((l_y + l_h) + 28) : (l_y - 28)));
if (((hxGet(hxField(this.s, 'off'), 1) > 0) || ((l_offs == true) && (1 == hxField(this.s, 't'))))) { { this.piece(1, l_ox__1, l_oy__1, 12);
this.a.txt(hxAdd('× ', hxGet(hxField(this.s, 'off'), 1)), (l_ox__1 + 18), l_oy__1, 16, (-1), true, (-1), null);
if (((l_offs == true) && (1 == hxField(this.s, 't')))) { { this.a.ring(l_ox__1, l_oy__1, 17, (-9699430), 3);
this.a.spot((l_ox__1 - 34), (l_oy__1 - 26), 96, 52, () { l_gthis.hop(200); }); } } } } } }
if ((this.gm != null)) { { dynamic l_c__5 = this.at(hxField(this.gm, 'f'), (() { if ((hxField(this.gm, 'f') < 24)) { { 
return ((hxGet(hxField(this.s, 'b'), hxField(this.gm, 'f')) < 0) ? (-hxGet(hxField(this.s, 'b'), hxField(this.gm, 'f'))) : hxGet(hxField(this.s, 'b'), hxField(this.gm, 'f'))); } } else { return 0; } })());
dynamic l_d = this.at(hxField(this.gm, 't'), ((hxField(this.gm, 't') < 24) ? (((hxGet(hxField(this.s, 'b'), hxField(this.gm, 't')) < 0) ? (-hxGet(hxField(this.s, 'b'), hxField(this.gm, 't'))) : hxGet(hxField(this.s, 'b'), hxField(this.gm, 't'))) - 1) : 0));
dynamic l_e = ((this.gt * this.gt) * (3 - (2 * this.gt)));
this.piece(this.gs, (hxGet(l_c__5, 0) + ((hxGet(l_d, 0) - hxGet(l_c__5, 0)) * l_e)), ((hxGet(l_c__5, 1) + ((hxGet(l_d, 1) - hxGet(l_c__5, 1)) * l_e)) - (HxMath.sin((this.gt * 3.141592653589793)) * 16)), (l_R * 1.08)); } }
if (((this.mode != '') && !(this.over == true))) { { dynamic l_f = ((this.roll > 0) ? this.faces : hxField(this.s, 'rolled'));
dynamic l_side = ((this.flip() == true) ? (1 - hxField(this.s, 't')) : hxField(this.s, 't'));
dynamic l_cx = ((l_side == 0) ? (l_x + (l_w * 0.755)) : (l_x + (l_w * 0.245)));
if (((this.roll > 0) || ((hxField(this.s, 'r') == true) && (l_f != null)))) { { dynamic l_lf = HxArr.copy(hxField(this.s, 'd'));
dynamic l_all = (((hxGet(l_f, 0) == hxGet(l_f, 1)) && (this.roll <= 0)) ? <dynamic>[hxGet(l_f, 0), hxGet(l_f, 0), hxGet(l_f, 0), hxGet(l_f, 0)] : l_f);
dynamic l_z = kg_U.min((l_u * 1.15), 40);
{ dynamic l_g__10 = 0;
dynamic l_g__11 = l_all.length;
while ((l_g__10 < l_g__11)) { dynamic l_k__1 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
dynamic l_used = ((this.roll <= 0) && !(HxArr.remove(l_lf, hxGet(l_all, l_k__1)) == true));
this.die(hxGet(l_all, l_k__1), (l_cx + (((l_k__1 - ((l_all.length - 1) / 2)) * l_z) * 1.2)), (l_y + (l_h / 2)), l_z, l_used, ((this.roll > 0) ? (HxMath.sin(((this.a.now * 30) + l_k__1)) * 0.4) : 0)); } } } } else { if ((this.can() == true)) { this.a.btn(hxAdd('🎲 ', this.a.T('Roll the dice', null)), (((l_cx - 84) < l_x) ? (l_x + 4) : (l_cx - 84)), ((l_y + (l_h / 2)) - 23), kg_U.min(168, (l_w * 0.46)), 46, () { l_gthis.play(<String, dynamic>{'f': 0, 't': 0, 'd': 0}); }, null, null); } } } } }
  dynamic die(dynamic l_v, dynamic l_x, dynamic l_y, dynamic l_z, dynamic l_used, dynamic l_t) { dynamic l_gthis = this;
this.p.save();
this.p.move(l_x, l_y);
this.p.turn(l_t);
if ((l_used == true)) { this.p.alpha(0.35); }
this.a.box((((-l_z) / 2) + 1), (((-l_z) / 2) + 3), l_z, l_z, (l_z * 0.2), 1711276032);
this.a.shade(((-l_z) / 2), ((-l_z) / 2), l_z, l_z, (l_z * 0.2), (-1), (-1515573));
dynamic l_o = (l_z * 0.26);
dynamic l_r = (l_z * 0.09);
dynamic l_d; l_d = (dynamic l_i, dynamic l_j) { l_gthis.a.disc((l_i * l_o), (l_j * l_o), l_r, (-12902640)); };
if ((hxMod(l_v, 2) == 1)) { l_d(0, 0); }
if ((l_v > 1)) { { l_d((-1), (-1));
l_d(1, 1); } }
if ((l_v > 3)) { { l_d(1, (-1));
l_d((-1), 1); } }
if ((l_v == 6)) { { l_d((-1), 0);
l_d(1, 0); } }
this.p.restore(); }
  dynamic hop(dynamic l_to) { { dynamic l_g = 0;
dynamic l_g__1 = this.r.legal(this.s);
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((((hxField(l_m, 'd') > 0) && (hxField(l_m, 'f') == this.from)) && (hxField(l_m, 't') == l_to))) { { this.play(l_m);
return true; } } } }
return false; }
  dynamic down(dynamic l_x, dynamic l_y) { if ((!(this.can() == true) || !(hxField(this.s, 'r') == true))) { return null; }
dynamic l_u = (this.bw / 13.2);
dynamic l_i = (-1);
if ((HxMath.abs(((l_x - this.bx) - (this.bw / 2))) < (l_u * 0.6))) { (l_i = 100); } else { { dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_q = this.pt(l_k);
if (((HxMath.abs((l_x - hxGet(l_q, 0))) < (l_u * 0.5)) && (((hxGet(l_q, 2) > 0) ? ((l_y < (this.by + (this.bh * 0.46))) && (l_y > (this.by - 10))) : ((l_y > (this.by + (this.bh * 0.54))) && (l_y < ((this.by + this.bh) + 10)))) == true))) { (l_i = l_k); } } } }
if ((l_i < 0)) { { if ((this.from >= 0)) { this.hop(200); }
(this.from = (-1));
return null; } }
if (((this.from >= 0) && (this.hop(l_i) == true))) { return null; }
(this.from = (-1));
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.r.legal(this.s);
while ((l_g__2 < l_g__3.length)) { dynamic l_m = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((hxField(l_m, 'd') > 0) && (hxField(l_m, 'f') == l_i))) { HxArr.push(l_g__1, l_m); } } }
dynamic l_l = l_g__1;
if ((l_l.length > 0)) { { (this.from = l_i);
this.a.sound('tap', 0.5); } } }
  dynamic up(dynamic l_x, dynamic l_y) { if (((this.from < 0) || !(this.can() == true))) { return null; }
dynamic l_f = this.from;
dynamic l_q = ((this.from < 24) ? hxGet(this.pt(this.from), 0) : (this.bx + (this.bw / 2)));
if ((HxMath.abs((l_x - l_q)) > ((this.bw / 13.2) * 0.7))) { { this.down(l_x, l_y);
if (((this.from != l_f) && (this.from >= 0))) { (this.from = (-1)); } } } }
  void nw_kg_TV(dynamic l_a) { dynamic l_r = (kg_TVR()..nw_kg_TVR());
nw_kg_Duo(l_a, 'tavli', l_r, <dynamic>['Light pieces', 'Dark pieces']);
(l_r.tr = (dynamic l_s) { return l_a.T(l_s, null); });
(this.flips = true);
(this.bg0 = (-8562116));
(this.bg1 = (-13755632));
(this.tap = '');
(this.delay = 0.55); }
}
class kg_TVR extends kg_Rules {
  static dynamic own(dynamic l_b, dynamic l_i, dynamic l_t) { if ((l_t == 0)) { return (hxGet(l_b, l_i) > 0); } else { return (hxGet(l_b, l_i) < 0); } }
  static dynamic home(dynamic l_s, dynamic l_t) { if ((hxGet(hxField(l_s, 'bar'), l_t) > 0)) { return false; }
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_b = hxField(l_s, 'b');
if (((((l_t == 0) ? (hxGet(l_b, l_i) > 0) : (hxGet(l_b, l_i) < 0)) == true) && !(((l_t == 1) ? (l_i >= 18) : (l_i <= 5)) == true))) { return false; } } }
return true; }
  static dynamic singles(dynamic l_s, dynamic l_t, dynamic l_d) { dynamic l_o = <dynamic>[];
dynamic l_g = ((l_t == 1) ? (-1) : 1);
if ((hxGet(hxField(l_s, 'bar'), l_t) > 0)) { { dynamic l_e = ((l_t == 1) ? (l_d - 1) : (24 - l_d));
if (((l_g * hxGet(hxField(l_s, 'b'), l_e)) >= (-1))) { HxArr.push(l_o, <String, dynamic>{'f': 100, 't': l_e, 'd': l_d}); }
return l_o; } }
dynamic l_h = kg_TVR.home(l_s, l_t);
{ dynamic l_g__1 = 0;
while ((l_g__1 < 24)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_b = hxField(l_s, 'b');
if (!(((l_t == 0) ? (hxGet(l_b, l_i) > 0) : (hxGet(l_b, l_i) < 0)) == true)) { continue; }
dynamic l_to = ((l_t == 1) ? (l_i + l_d) : (l_i - l_d));
if (((l_to >= 0) && (l_to < 24))) { { if (((l_g * hxGet(hxField(l_s, 'b'), l_to)) >= (-1))) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': l_to, 'd': l_d}); }
continue; } }
if (!(l_h == true)) { continue; }
if ((((l_t == 1) ? (l_to == 24) : (l_to == (-1))) == true)) { { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': 200, 'd': l_d});
continue; } }
dynamic l_far = false;
{ dynamic l_g__2 = 0;
while ((l_g__2 < 24)) { dynamic l_j = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_b__1 = hxField(l_s, 'b');
if (((((l_t == 0) ? (hxGet(l_b__1, l_j) > 0) : (hxGet(l_b__1, l_j) < 0)) == true) && (((l_t == 1) ? ((l_j >= 18) && (l_j < l_i)) : ((l_j <= 5) && (l_j > l_i))) == true))) { (l_far = true); } } }
if (!(l_far == true)) { HxArr.push(l_o, <String, dynamic>{'f': l_i, 't': 200, 'd': l_d}); } } }
return l_o; }
  static dynamic one(dynamic l_s, dynamic l_m) { dynamic l_b = HxArr.copy(hxField(l_s, 'b'));
dynamic l_bar = HxArr.copy(hxField(l_s, 'bar'));
dynamic l_off = HxArr.copy(hxField(l_s, 'off'));
dynamic l_t = hxField(l_s, 't');
dynamic l_g = ((l_t == 1) ? (-1) : 1);
dynamic l_d = HxArr.copy(hxField(l_s, 'd'));
if ((hxField(l_m, 'f') == 100)) { hxPost(hxGet(l_bar, l_t), hxSet(l_bar, l_t, hxGet(l_bar, l_t) - 1)); } else { (hxSet(l_b, hxField(l_m, 'f'), (hxGet(l_b, hxField(l_m, 'f')) - l_g))); }
if ((hxField(l_m, 't') == 200)) { hxPost(hxGet(l_off, l_t), hxSet(l_off, l_t, hxGet(l_off, l_t) + 1)); } else { { if (((l_g * hxGet(l_b, hxField(l_m, 't'))) == (-1))) { { (hxSet(l_b, hxField(l_m, 't'), 0));
hxPost(hxGet(l_bar, (1 - l_t)), hxSet(l_bar, (1 - l_t), hxGet(l_bar, (1 - l_t)) + 1)); } }
(hxSet(l_b, hxField(l_m, 't'), (hxGet(l_b, hxField(l_m, 't')) + l_g))); } }
HxArr.remove(l_d, hxField(l_m, 'd'));
return <String, dynamic>{'b': l_b, 'bar': l_bar, 'off': l_off, 't': l_t, 'd': l_d, 'r': true, 'rolled': hxField(l_s, 'rolled')}; }
  static dynamic seqs(dynamic l_s) { dynamic l_all = <dynamic>[];
dynamic l_mx = <dynamic>[0];
dynamic l_seen = HxStringMap();
dynamic l_go = <dynamic>[null];
(hxSet(l_go, 0, (dynamic l_x, dynamic l_path) { dynamic l_k = hxAdd(hxAdd(hxAdd(HxArr.join(hxField(l_x, 'b'), ','), HxArr.join(hxField(l_x, 'bar'), '.')), HxArr.join(hxField(l_x, 'd'), '')), (((l_path.length > 0) && (l_path.length < 2)) ? hxAdd(hxAdd(hxAdd('', hxField(hxGet(l_path, 0), 'f')), '-'), hxField(hxGet(l_path, 0), 't')) : ''));
if ((l_path.length > 1)) { { if ((l_seen.exists(l_k) == true)) { return null; }
l_seen.set(l_k, true); } }
dynamic l_any = false;
dynamic l_u = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_x, 'd');
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((HxArr.indexOf(l_u, l_d, null) >= 0)) { continue; }
HxArr.push(l_u, l_d);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_TVR.singles(l_x, hxField(l_x, 't'), l_d);
while ((l_g__2 < l_g__3.length)) { dynamic l_m = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
(l_any = true);
hxGet(l_go, 0)(kg_TVR.one(l_x, l_m), HxArr.concat(l_path, <dynamic>[l_m])); } } } }
if (!(l_any == true)) { { HxArr.push(l_all, <String, dynamic>{'p': l_path, 's': l_x});
if ((l_path.length > hxGet(l_mx, 0))) { (hxSet(l_mx, 0, l_path.length)); } } } }));
hxGet(l_go, 0)(l_s, <dynamic>[]);
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_all.length)) { dynamic l_x__1 = hxGet(l_all, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((hxField(l_x__1, 'p').length == hxGet(l_mx, 0))) { HxArr.push(l_g__4, l_x__1); } } }
dynamic l_o = l_g__4;
if ((((hxGet(l_mx, 0) == 1) && (hxField(l_s, 'd').length == 2)) && (hxGet(hxField(l_s, 'd'), 0) != hxGet(hxField(l_s, 'd'), 1)))) { { dynamic l_hi = ((hxGet(hxField(l_s, 'd'), 0) > hxGet(hxField(l_s, 'd'), 1)) ? hxGet(hxField(l_s, 'd'), 0) : hxGet(hxField(l_s, 'd'), 1));
dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
while ((l_g__7 < l_o.length)) { dynamic l_x__2 = hxGet(l_o, l_g__7);
(l_g__7 = l_g__7 + 1);
if ((hxField(hxGet(hxField(l_x__2, 'p'), 0), 'd') == l_hi)) { HxArr.push(l_g__6, l_x__2); } } }
dynamic l_w = l_g__6;
if ((l_w.length > 0)) { (l_o = l_w); } } }
return l_o; }
  static dynamic longest(dynamic l_s) { dynamic l_best = 0;
dynamic l_u = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_s, 'd');
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((HxArr.indexOf(l_u, l_d, null) >= 0)) { continue; }
HxArr.push(l_u, l_d);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_TVR.singles(l_s, hxField(l_s, 't'), l_d);
while ((l_g__2 < l_g__3.length)) { dynamic l_m = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_k = (1 + ((hxField(l_s, 'd').length > 1) ? kg_TVR.longest(kg_TVR.one(l_s, l_m)) : 0));
if ((l_k > l_best)) { (l_best = l_k); }
if ((l_best == hxField(l_s, 'd').length)) { return l_best; } } } } }
return l_best; }
  static dynamic good(dynamic l_s, dynamic l_t) { dynamic l_g = ((l_t == 1) ? (-1) : 1);
dynamic l_p0 = (hxGet(hxField(l_s, 'bar'), 0) * 25);
dynamic l_p1 = (hxGet(hxField(l_s, 'bar'), 1) * 25);
dynamic l_bl = 0;
dynamic l_md = 0.0;
{ dynamic l_g__1 = 0;
while ((l_g__1 < 24)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_v = hxGet(hxField(l_s, 'b'), l_i);
if ((l_v > 0)) { (l_p0 = (l_p0 + (l_v * (l_i + 1)))); } else { if ((l_v < 0)) { (l_p1 = (l_p1 - (l_v * (24 - l_i)))); } }
if (((l_g * l_v) == 1)) { { dynamic l_g__2 = 0;
while ((l_g__2 < 24)) { dynamic l_j = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((l_g * hxGet(hxField(l_s, 'b'), l_j)) < 0)) { { dynamic l_d = ((l_t == 1) ? (l_j - l_i) : (l_i - l_j));
if (((l_d > 0) && (l_d <= 12))) { (l_bl = (l_bl + ((l_d <= 6) ? 2 : 1))); } } } } } }
if (((l_g * l_v) >= 2)) { { (l_md = l_md + 1);
if ((((l_t == 1) ? (l_i >= 18) : (l_i <= 5)) == true)) { (l_md = (l_md + 1.5)); } } } } }
return (((((((l_t == 1) ? (l_p0 - l_p1) : (l_p1 - l_p0)) * 1.2) + (l_md * 4)) - (l_bl * 3)) + ((hxGet(hxField(l_s, 'off'), l_t) - hxGet(hxField(l_s, 'off'), (1 - l_t))) * 8)) + ((hxGet(hxField(l_s, 'bar'), (1 - l_t)) - hxGet(hxField(l_s, 'bar'), l_t)) * 12)); }
  dynamic init(dynamic l_n) { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0); }
dynamic l_b = l_g;
(hxSet(l_b, 23, 2));
(hxSet(l_b, 12, 5));
(hxSet(l_b, 7, 3));
(hxSet(l_b, 5, 5));
(hxSet(l_b, 0, (-2)));
(hxSet(l_b, 11, (-5)));
(hxSet(l_b, 16, (-3)));
(hxSet(l_b, 18, (-5)));
return <String, dynamic>{'b': l_b, 'bar': <dynamic>[0, 0], 'off': <dynamic>[0, 0], 't': 0, 'd': <dynamic>[], 'r': false}; }
  dynamic turn(dynamic l_s) { return hxField(l_s, 't'); }
  dynamic legal(dynamic l_s) { if (!(hxField(l_s, 'r') == true)) { return <dynamic>[<String, dynamic>{'f': 0, 't': 0, 'd': 0}]; }
dynamic l_o = <dynamic>[];
dynamic l_mx = kg_TVR.longest(l_s);
dynamic l_u = <dynamic>[];
if ((l_mx == 0)) { return <dynamic>[<String, dynamic>{'f': 0, 't': 0, 'd': (-1)}]; }
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_s, 'd');
while ((l_g < l_g__1.length)) { dynamic l_d = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((HxArr.indexOf(l_u, l_d, null) >= 0)) { continue; }
HxArr.push(l_u, l_d);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_TVR.singles(l_s, hxField(l_s, 't'), l_d);
while ((l_g__2 < l_g__3.length)) { dynamic l_m = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((1 + (((hxField(l_s, 'd').length > 1) && (l_mx > 1)) ? kg_TVR.longest(kg_TVR.one(l_s, l_m)) : 0)) >= l_mx)) { HxArr.push(l_o, l_m); } } } } }
if ((((l_mx == 1) && (hxField(l_s, 'd').length == 2)) && (hxGet(hxField(l_s, 'd'), 0) != hxGet(hxField(l_s, 'd'), 1)))) { { dynamic l_hi = ((hxGet(hxField(l_s, 'd'), 0) > hxGet(hxField(l_s, 'd'), 1)) ? hxGet(hxField(l_s, 'd'), 0) : hxGet(hxField(l_s, 'd'), 1));
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
while ((l_g__5 < l_o.length)) { dynamic l_m__1 = hxGet(l_o, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((hxField(l_m__1, 'd') == l_hi)) { HxArr.push(l_g__4, l_m__1); } } }
dynamic l_w = l_g__4;
if ((l_w.length > 0)) { (l_o = l_w); } } }
return l_o; }
  dynamic apply(dynamic l_s, dynamic l_m) { if ((hxField(l_m, 'd') == 0)) { { dynamic l_a = kg_U.ri(1, 6);
dynamic l_b = kg_U.ri(1, 6);
return <String, dynamic>{'b': hxField(l_s, 'b'), 'bar': hxField(l_s, 'bar'), 'off': hxField(l_s, 'off'), 't': hxField(l_s, 't'), 'd': ((l_a == l_b) ? <dynamic>[l_a, l_a, l_a, l_a] : <dynamic>[l_a, l_b]), 'r': true, 'rolled': <dynamic>[l_a, l_b]}; } }
if ((hxField(l_m, 'd') < 0)) { return <String, dynamic>{'b': hxField(l_s, 'b'), 'bar': hxField(l_s, 'bar'), 'off': hxField(l_s, 'off'), 't': (1 - hxField(l_s, 't')), 'd': <dynamic>[], 'r': false, 'rolled': hxField(l_s, 'rolled')}; }
dynamic l_n = kg_TVR.one(l_s, l_m);
if ((hxGet(hxField(l_n, 'off'), hxField(l_s, 't')) == 15)) { return l_n; }
if (((hxField(l_n, 'd').length == 0) || (kg_TVR.longest(l_n) == 0))) { { (hxPut(l_n, 't', (1 - hxField(l_s, 't'))));
(hxPut(l_n, 'd', <dynamic>[]));
(hxPut(l_n, 'r', false)); } }
return l_n; }
  dynamic tr;
  dynamic result(dynamic l_s) { { if ((hxGet(hxField(l_s, 'off'), 0) == 15)) { return <String, dynamic>{'w': 0, 'text': ((hxGet(hxField(l_s, 'off'), 1) > 0) ? null : this.tr('A double win (mars): the other side had not borne off any checker.'))}; }
if ((hxGet(hxField(l_s, 'off'), 1) == 15)) { return <String, dynamic>{'w': 1, 'text': ((hxGet(hxField(l_s, 'off'), 0) > 0) ? null : this.tr('A double win (mars): the other side had not borne off any checker.'))}; } }
return null; }
  dynamic plan = <dynamic>[];
  dynamic key = '';
  dynamic ai(dynamic l_s, dynamic l_l) { if (!(hxField(l_s, 'r') == true)) { return <String, dynamic>{'f': 0, 't': 0, 'd': 0}; }
dynamic l_k = hxAdd(HxArr.join(hxField(l_s, 'b'), ','), HxArr.join(hxField(l_s, 'd'), ''));
if (((l_k == this.key) && (this.plan.length > 0))) { { dynamic l_m = HxArr.shift(this.plan);
dynamic l_n = kg_TVR.one(l_s, l_m);
(this.key = hxAdd(HxArr.join(hxField(l_n, 'b'), ','), HxArr.join(hxField(l_n, 'd'), '')));
return l_m; } }
dynamic l_q = kg_TVR.seqs(l_s);
if (((l_q.length == 0) || (hxField(hxGet(l_q, 0), 'p').length == 0))) { return <String, dynamic>{'f': 0, 't': 0, 'd': (-1)}; }
dynamic l_b = null;
dynamic l_bv = -1e9;
dynamic l_z = ((l_l == 'easy') ? 60 : ((l_l == 'medium') ? 12 : 0));
{ dynamic l_g = 0;
while ((l_g < l_q.length)) { dynamic l_x = hxGet(l_q, l_g);
(l_g = l_g + 1);
dynamic l_v = (kg_TVR.good(hxField(l_x, 's'), hxField(l_s, 't')) + ((kg_U.rnd() - 0.5) * l_z));
if ((l_v > l_bv)) { { (l_bv = l_v);
(l_b = l_x); } } } }
(this.plan = HxArr.copy(hxField(l_b, 'p')));
dynamic l_m__1 = HxArr.shift(this.plan);
dynamic l_n__1 = kg_TVR.one(l_s, l_m__1);
(this.key = hxAdd(HxArr.join(hxField(l_n__1, 'b'), ','), HxArr.join(hxField(l_n__1, 'd'), '')));
return l_m__1; }
  void nw_kg_TVR() { nw_kg_Rules(); }
}
class kg_Duel extends kg_Game {
  dynamic names;
  dynamic cpu = false;
  dynamic cat = 'mixed';
  dynamic qs;
  dynamic qi = 0;
  dynamic turn = 0;
  dynamic score = <dynamic>[0, 0];
  dynamic asked = <dynamic>[0, 0];
  dynamic run = <dynamic>[0, 0];
  dynamic life = <dynamic>[true, true];
  dynamic q;
  dynamic N = 5;
  dynamic secs = 0;
  dynamic net;
  dynamic sess;
  dynamic st;
  dynamic onl = false;
  dynamic oks = <dynamic>[];
  dynamic start() { this.setup(); }
  dynamic setup() { dynamic l_gthis = this;
(this.over = true);
this.net.stop();
(this.q = null);
(this.qs = null);
(this.score = <dynamic>[0, 0]);
(this.asked = <dynamic>[0, 0]);
(this.run = <dynamic>[0, 0]);
(this.life = <dynamic>[true, true]);
(this.qi = 0);
(this.turn = 0);
(this.onl = false);
this.a.show('⚔️', this.a.T('Quiz Duel', null), this.a.T('Play the computer, or two players take turns on this device. {0} questions each. Three right in a row earns a bonus point, and each player has one 📖 Scripture help.', <dynamic>[this.N]), <dynamic>[<String, dynamic>{'t': hxAdd('💻 ', this.a.T('Against the computer', null)), 'f': () { l_gthis.cats(() { l_gthis.begin(true); }); }, 'main': true}, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('2 players, one phone', null)), 'f': () { l_gthis.cats(() { l_gthis.begin(false); }); }, 'main': false}, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': () { l_gthis.net.choose('duel', () { return l_gthis.fresh(1); }, (dynamic l_s, dynamic l_d) { (l_gthis.sess = l_s);
l_gthis.online(l_d); }, l_gthis.setup); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic cats(dynamic l_go) { dynamic l_gthis = this;
dynamic l_b = <dynamic>[];
{ { dynamic l_c_0 = <dynamic>[];
(hxSet(l_c_0, 0, 'mixed'));
dynamic l_c_1 = 'Mixed';
dynamic l_c_2 = '🎲';
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(l_c_2, ' '), this.a.T(l_c_1, null)), 'f': () { (l_gthis.cat = hxGet(l_c_0, 0));
l_go(); }, 'main': (l_b.length == 0)}); }
{ dynamic l_c_0__1 = <dynamic>[];
(hxSet(l_c_0__1, 0, 'ot'));
dynamic l_c_1__1 = 'Old Testament';
dynamic l_c_2__1 = '📜';
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(l_c_2__1, ' '), this.a.T(l_c_1__1, null)), 'f': () { (l_gthis.cat = hxGet(l_c_0__1, 0));
l_go(); }, 'main': (l_b.length == 0)}); }
{ dynamic l_c_0__2 = <dynamic>[];
(hxSet(l_c_0__2, 0, 'nt'));
dynamic l_c_1__2 = 'New Testament';
dynamic l_c_2__2 = '✝';
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(l_c_2__2, ' '), this.a.T(l_c_1__2, null)), 'f': () { (l_gthis.cat = hxGet(l_c_0__2, 0));
l_go(); }, 'main': (l_b.length == 0)}); }
{ dynamic l_c_0__3 = <dynamic>[];
(hxSet(l_c_0__3, 0, 'church'));
dynamic l_c_1__3 = 'Church & Saints';
dynamic l_c_2__3 = '⛪';
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(hxAdd(l_c_2__3, ' '), this.a.T(l_c_1__3, null)), 'f': () { (l_gthis.cat = hxGet(l_c_0__3, 0));
l_go(); }, 'main': (l_b.length == 0)}); } }
this.a.show('📖', this.a.T('Choose a category:', null), '', l_b, this.setup, null); }
  dynamic begin(dynamic l_c) { (this.cpu = l_c);
(this.names = ((l_c == true) ? <dynamic>[this.a.T('You', null), this.a.T('Computer', null)] : <dynamic>[this.a.T('Player 1', null), this.a.T('Player 2', null)]));
(this.qs = kg_Bank.questions(this.a, this.a.level, this.cat));
this.a.shut();
(this.over = false);
this.next(); }
  dynamic next() { dynamic l_gthis = this;
(this.q = null);
if ((this.cpu == true)) { { if ((this.turn == 0)) { this.ask(); } else { this.a.after(0.7, this.ask); } } } else { this.a.show(((this.turn == 0) ? '1️⃣' : '2️⃣'), hxGet(this.names, this.turn), this.a.T('Question {0} of {1}', <dynamic>[(hxGet(this.asked, this.turn) + 1), this.N]), <dynamic>[<String, dynamic>{'t': this.a.T('I am ready', null), 'f': () { l_gthis.a.shut();
l_gthis.ask(); }, 'main': true}], null, null); } }
  dynamic ask() { dynamic l_gthis = this;
dynamic l_x = hxGet(this.qs, hxMod(hxPost(this.qi, this.qi = this.qi + 1), this.qs.length));
dynamic l_c = ((this.cpu == true) && (this.turn == 1));
(this.q = (kg_Ask()..nw_kg_Ask(this.a, hxField(l_x, 'q'), hxField(l_x, 'a'), ((l_c == true) ? 0 : this.secs), this.answered)));
if ((l_c == true)) { { (this.q.lock = true);
this.a.after(1.9, () { dynamic l_k = (kg_U.rnd() < ((l_gthis.a.level == 'easy') ? 0.45 : ((l_gthis.a.level == 'medium') ? 0.6 : 0.75)));
dynamic l_i = HxArr.indexOf(l_gthis.q.an, l_gthis.q.right, null);
if (!(l_k == true)) { (l_i = hxMod(((l_i + 1) + hxInt((kg_U.rnd() * (l_gthis.q.an.length - 1)))), l_gthis.q.an.length)); }
l_gthis.q.choose(l_i); }); } }
this.a.touch(); }
  dynamic answered(dynamic l_ok) { hxPost(hxGet(this.asked, this.turn), hxSet(this.asked, this.turn, hxGet(this.asked, this.turn) + 1));
if ((l_ok == true)) { { hxPost(hxGet(this.score, this.turn), hxSet(this.score, this.turn, hxGet(this.score, this.turn) + 1));
if (((hxSet(this.run, this.turn, hxGet(this.run, this.turn) + 1)) == 3)) { { hxPost(hxGet(this.score, this.turn), hxSet(this.score, this.turn, hxGet(this.score, this.turn) + 1));
(hxSet(this.run, this.turn, 0));
this.a.sound('collect', null);
this.a.say('⭐ +1', 1.5); } } } } else { (hxSet(this.run, this.turn, 0)); }
if (((hxGet(this.asked, 0) >= this.N) && (hxGet(this.asked, 1) >= this.N))) { { (this.q = null);
dynamic l_t = hxAdd(hxAdd(hxGet(this.score, 0), ' – '), hxGet(this.score, 1));
if ((hxGet(this.score, 0) == hxGet(this.score, 1))) { this.a.show('🤝', this.a.T('A draw! Well played.', null), l_t, this.ends(), null, null); } else { if (((this.cpu == true) && (hxGet(this.score, 1) > hxGet(this.score, 0)))) { this.a.lost(l_t, '🙂', 'The computer won this time. Well played!'); } else { this.a.won(hxAdd(hxAdd(((this.cpu == true) ? this.a.T('You won the game!', null) : hxAdd(hxAdd(hxGet(this.names, ((hxGet(this.score, 0) > hxGet(this.score, 1)) ? 0 : 1)), ' '), this.a.T('wins the game!', null))), ' '), l_t), this.cpu, null); } }
(this.over = true);
return null; } }
(this.turn = (1 - this.turn));
this.next(); }
  dynamic ends() { return <dynamic>[<String, dynamic>{'t': this.a.T('Play again', null), 'f': this.a.start, 'main': true}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}]; }
  dynamic fresh(dynamic l_n) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = HxArr.slice(kg_Bank.questions(this.a, this.a.level, this.cat), 0, this.N);
while ((l_g__1 < l_g__2.length)) { dynamic l_x = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'q': hxField(l_x, 'q'), 'a': hxField(l_x, 'a')}); } }
return <String, dynamic>{'qs': l_g, 'res': <String, dynamic>{}, 'n': l_n}; }
  dynamic res(dynamic l_k) { return kg_Net.at(hxField(this.st, 'res'), l_k); }
  dynamic online(dynamic l_d) { dynamic l_gthis = this;
(this.onl = true);
(this.st = hxField(l_d, 'state'));
this.net.watch(this.sess, (dynamic l_x, dynamic l_same) { if ((l_x == null)) { { l_gthis.a.say(l_gthis.a.T('This online game has ended.', null), 5);
return null; } }
if ((l_same == true)) { return null; }
dynamic l_mine = (l_gthis.res(hxField(l_gthis.sess, 'seat')) != null);
dynamic l_on = hxField(l_gthis.st, 'n');
dynamic l_nn = hxField(hxField(l_x, 'state'), 'n');
(l_gthis.st = hxField(l_x, 'state'));
if (((l_mine == true) || (l_on != l_nn))) { l_gthis.stand(); } });
this.stand(); }
  dynamic stand() { dynamic l_gthis = this;
(this.q = null);
dynamic l_me = this.res(hxField(this.sess, 'seat'));
dynamic l_him = this.res((1 - hxField(this.sess, 'seat')));
dynamic l_nq = hxField(this.st, 'qs').length;
dynamic l_sd = <String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share('duel', hxField(l_gthis.sess, 'code')); }, 'main': false};
if ((l_me == null)) { { this.a.show('⚔️', kg_Net.two(hxField(this.sess, 'code')), hxAdd(hxAdd(l_nq, ' '), this.a.T('questions. Your friend gets the same ones. Answer when you are ready; the scores are compared when you have both answered.', null)), <dynamic>[<String, dynamic>{'t': hxAdd('▶ ', this.a.T('Start', null)), 'f': () { l_gthis.a.shut();
(l_gthis.over = false);
(l_gthis.qi = 0);
(l_gthis.score = <dynamic>[0, 0]);
(l_gthis.oks = <dynamic>[]);
l_gthis.oneq(); }, 'main': true}, l_sd], this.setup, null);
return null; } }
if ((l_him == null)) { { this.a.show('⏳', hxAdd(hxAdd(hxAdd('⭐ ', HxStd.string(hxField(l_me, 'score'))), ' / '), HxStd.string(l_nq)), this.a.T('Waiting for your friend to answer the same questions…', null), <dynamic>[l_sd, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.setup, null);
return null; } }
dynamic l_x = HxStd.parseInt(HxStd.string(hxField(l_me, 'score')));
dynamic l_y = HxStd.parseInt(HxStd.string(hxField(l_him, 'score')));
if ((l_x >= l_y)) { this.a.confetti(); }
this.a.sound(((l_x >= l_y) ? 'success' : 'good'), null);
dynamic l_tmp = this.a;
dynamic l_tmp__1 = this.a.T(((l_x == l_y) ? 'A draw! Well played.' : ((l_x > l_y) ? 'You won the game!' : 'Your friend won this time. Well played!')), null);
dynamic l_tmp__2 = hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('You', null), ' '), l_x), ' · '), this.net.friend()), ' '), l_y);
l_tmp.show(((l_x == l_y) ? '🤝' : ((l_x > l_y) ? '🎉' : '🙂')), l_tmp__1, l_tmp__2, <dynamic>[<String, dynamic>{'t': this.a.T('Play again', null), 'f': () { dynamic l_n = ((hxField(l_gthis.st, 'n') == null) ? 1 : hxField(l_gthis.st, 'n'));
dynamic l_w = l_gthis.fresh((l_n + 1));
l_gthis.net.put(l_gthis.sess, l_w, () { (l_gthis.st = l_w);
l_gthis.stand(); }, (dynamic l_d) { (l_gthis.st = hxField(l_d, 'state'));
l_gthis.stand(); }, (dynamic l_s) { l_gthis.a.say(l_s, null); }); }, 'main': true}, <String, dynamic>{'t': this.a.T('Choose again', null), 'f': this.setup, 'main': false}], this.setup, null); }
  dynamic oneq() { dynamic l_gthis = this;
dynamic l_l = hxField(this.st, 'qs');
if ((this.qi >= l_l.length)) { { (this.q = null);
(this.over = true);
this.a.show('🌐', this.a.T('One moment…', null), '', <dynamic>[], null, null);
dynamic l_r = <String, dynamic>{'score': hxGet(this.score, 0), 'ok': this.oks};
this.net.update(this.sess, ([dynamic l_c]) { if ((l_c == null)) { (l_c = l_gthis.st); }
(hxPut(l_c, 'res', kg_Net.named(hxField(l_c, 'res'))));
HxReflect.setField(hxField(l_c, 'res'), hxAdd('', hxField(l_gthis.sess, 'seat')), l_r);
return l_c; }, (dynamic l_d) { (l_gthis.st = hxField(l_d, 'state'));
l_gthis.stand(); }, (dynamic l_w) { l_gthis.a.show('🌐', l_w, '', l_gthis.ends(), null, null); }, null);
return null; } }
dynamic l_x = hxGet(l_l, this.qi);
(this.q = (kg_Ask()..nw_kg_Ask(this.a, hxField(l_x, 'q'), hxField(l_x, 'a'), this.secs, (dynamic l_ok) { HxArr.push(l_gthis.oks, l_ok);
if ((l_ok == true)) { hxPost(hxGet(l_gthis.score, 0), hxSet(l_gthis.score, 0, hxGet(l_gthis.score, 0) + 1)); }
hxPost(l_gthis.qi, l_gthis.qi = l_gthis.qi + 1);
l_gthis.oneq(); }))); }
  dynamic leave() { this.net.stop(); }
  dynamic idle(dynamic l_dt) { this.net.step(l_dt); }
  dynamic step(dynamic l_dt) { if ((this.q != null)) { return this.q.step(l_dt); } else { return false; } }
  dynamic help() { return this.a.T('Who knows the Bible best? Play the computer or a friend', null); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.shade(0, 0, l_w, l_h, 0, (-7455930), (-13758432));
if ((((this.q == null) && (this.qs == null)) && !(this.onl == true))) { return null; }
dynamic l_tp = (this.a.top + 8);
if ((this.onl == true)) { this.a.txt(hxAdd(hxAdd(kg_U.min((this.qi + 1), this.N), ' · ⭐ '), hxGet(this.score, 0)), (l_w / 2), (l_tp + 20), 18, (-1), true, null, null); } else { { { dynamic l_pw = kg_U.min(160, ((l_w - 76) / 2));
dynamic l_x = ((this.a.rtl == true) ? (((l_w - 8) - l_pw) - (0 * (l_pw + 6))) : (8 + (0 * (l_pw + 6))));
dynamic l_on = (this.turn == 0);
this.a.box(l_x, l_tp, l_pw, 42, 14, ((l_on == true) ? (-3121) : 1157627903));
if ((l_on == true)) { this.a.edge(l_x, l_tp, l_pw, 42, 14, (-868018), 2.5); }
this.a.txt(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxGet(this.names, 0), '  '), hxGet(this.score, 0)), '  '), hxGet(this.asked, 0)), '/'), this.N), (l_x + (l_pw / 2)), (l_tp + 21), 15, ((l_on == true) ? (-14016707) : (-1)), true, 0, (l_pw - 14)); }
{ dynamic l_pw__1 = kg_U.min(160, ((l_w - 76) / 2));
dynamic l_x__1 = ((this.a.rtl == true) ? (((l_w - 8) - l_pw__1) - (l_pw__1 + 6)) : (8 + (l_pw__1 + 6)));
dynamic l_on__1 = (this.turn == 1);
this.a.box(l_x__1, l_tp, l_pw__1, 42, 14, ((l_on__1 == true) ? (-3121) : 1157627903));
if ((l_on__1 == true)) { this.a.edge(l_x__1, l_tp, l_pw__1, 42, 14, (-868018), 2.5); }
this.a.txt(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxGet(this.names, 1), '  '), hxGet(this.score, 1)), '  '), hxGet(this.asked, 1)), '/'), this.N), (l_x__1 + (l_pw__1 / 2)), (l_tp + 21), 15, ((l_on__1 == true) ? (-14016707) : (-1)), true, 0, (l_pw__1 - 14)); } } }
if ((this.q == null)) { return null; }
dynamic l_bw = kg_U.min((l_w - 24), 700);
dynamic l_lf = ((((!(this.onl == true) && (hxGet(this.life, this.turn) == true)) && !((this.cpu == true) && (this.turn == 1))) && (this.q.got < 0)) && (this.q.an.length > 3));
this.q.draw(((l_w - l_bw) / 2), (l_tp + 56), l_bw, ((((l_h - l_tp) - 66) - this.a.bottom) - ((l_lf == true) ? 56 : 10)));
if ((l_lf == true)) { this.a.btn(hxAdd('📖 ', this.a.T('Scripture help (removes 2 wrong answers)', null)), ((l_w - l_bw) / 2), ((l_h - this.a.bottom) - 52), l_bw, 42, () { (hxSet(l_gthis.life, l_gthis.turn, false));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = l_gthis.q.an.length;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxGet(l_gthis.q.an, l_i) != l_gthis.q.right)) { HxArr.push(l_g, l_i); } } }
dynamic l_o = kg_U.shuffle(l_g);
(l_gthis.q.off = HxArr.slice(l_o, 0, 2));
l_gthis.a.sound('flip', null); }, false, null); } }
  dynamic key(dynamic l_k) { dynamic l_i = HxStr.indexOf('1234', l_k, null);
if (((((((this.q != null) && (l_i >= 0)) && (l_k.length == 1)) && (l_i < this.q.an.length)) && !(this.q.lock == true)) && (HxArr.indexOf(this.q.off, l_i, null) < 0))) { { this.q.choose(l_i);
return true; } }
return false; }
  void nw_kg_Duel(dynamic l_a) { nw_kg_Game(l_a);
(this.net = (kg_Net()..nw_kg_Net(l_a)));
(this.N = ((l_a.level == 'easy') ? 5 : ((l_a.level == 'medium') ? 7 : 10)));
(this.secs = ((l_a.level == 'hard') ? 20 : 0)); }
}
class kg_WhoTwo extends kg_Game {
  static dynamic WHO = <dynamic>[<dynamic>['👴', 'Abraham'], <dynamic>['👵', 'Sarah'], <dynamic>['🧺', 'Moses'], <dynamic>['💃', 'Miriam'], <dynamic>['🎵', 'David'], <dynamic>['🌾', 'Ruth'], <dynamic>['👑', 'Esther'], <dynamic>['🦁', 'Daniel'], <dynamic>['🔥', 'Elijah'], <dynamic>['🐋', 'Jonah'], <dynamic>['🚢', 'Noah'], <dynamic>['🧥', 'Joseph'], <dynamic>['🌹', 'The Virgin Mary'], <dynamic>['🦗', 'John the Baptist'], <dynamic>['🗝️', 'Peter'], <dynamic>['✉️', 'Paul'], <dynamic>['🎣', 'Andrew'], <dynamic>['🏺', 'Mary Magdalene'], <dynamic>['🍲', 'Martha'], <dynamic>['⚰️', 'Lazarus'], <dynamic>['🌳', 'Zacchaeus'], <dynamic>['🌙', 'Nicodemus'], <dynamic>['✋', 'Thomas'], <dynamic>['🪨', 'Stephen']];
  dynamic net;
  dynamic sess;
  dynamic st;
  dynamic on = false;
  dynamic down0 = kg_Fill.no(24);
  dynamic fl = kg_Fill.nil(24);
  dynamic guess = false;
  dynamic local = false;
  dynamic pass = 0;
  dynamic secret = <dynamic>[(-1), (-1)];
  dynamic busyN = false;
  dynamic start() { this.setup(); }
  dynamic setup() { dynamic l_gthis = this;
this.net.stop();
(this.on = false);
(this.local = false);
(this.over = true);
(this.guess = false);
dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false); }
(this.down0 = l_g);
this.a.show('❓', this.a.T('Who Am I? for two', null), this.a.T('Each player secretly chooses a person from the Bible. Take turns asking questions that can be answered yes or no, turn down the cards that do not fit, and be the first to guess the other’s person.', null), <dynamic>[<String, dynamic>{'t': hxAdd('🃏 ', this.a.T('Just the cards', null)), 'f': () { l_gthis.a.shut();
(l_gthis.local = true);
(l_gthis.over = false);
l_gthis.a.say(l_gthis.a.T('Sitting together? Each of you thinks of a person from the cards, and you ask your questions out loud: use the cards on one phone to turn down who it cannot be.', null), 9); }, 'main': true}, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': () { l_gthis.net.choose('whoami2', () { return <String, dynamic>{'sec': <String, dynamic>{}, 'log': <dynamic>[], 't': 0, 'win': (-1), 'n': 1}; }, (dynamic l_s, dynamic l_d) { (l_gthis.sess = l_s);
l_gthis.online(l_d); }, l_gthis.setup); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic online(dynamic l_d) { dynamic l_gthis = this;
(this.on = true);
(this.over = false);
(this.st = hxField(l_d, 'state'));
this.net.watch(this.sess, (dynamic l_x, dynamic l_same) { if ((l_x == null)) { { l_gthis.a.say(l_gthis.a.T('This online game has ended.', null), 5);
return null; } }
if ((l_same == true)) { return null; }
dynamic l_l = l_gthis.log().length;
dynamic l_nn = hxField(l_gthis.st, 'n');
(l_gthis.st = hxField(l_x, 'state'));
if ((l_nn != hxField(l_gthis.st, 'n'))) { { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false); }
(l_gthis.down0 = l_g); } }
if ((l_gthis.log().length != l_l)) { l_gthis.a.sound('bell', null); }
l_gthis.look(); });
this.look(); }
  dynamic log() { if ((hxField(this.st, 'log') == null)) { return <dynamic>[]; } else { return hxField(this.st, 'log'); } }
  dynamic sec(dynamic l_k) { dynamic l_v = kg_Net.at(hxField(this.st, 'sec'), l_k);
if ((l_v == null)) { return (-1); } else { return l_v; } }
  dynamic send(dynamic l_f) { dynamic l_gthis = this;
(this.busyN = true);
this.net.update(this.sess, ([dynamic l_c]) { if ((l_c == null)) { (l_c = l_gthis.st); }
(hxPut(l_c, 'sec', kg_Net.named(hxField(l_c, 'sec'))));
if ((hxField(l_c, 'log') == null)) { (hxPut(l_c, 'log', <dynamic>[])); }
l_f(l_c);
return l_c; }, (dynamic l_d) { (l_gthis.busyN = false);
(l_gthis.st = hxField(l_d, 'state'));
l_gthis.look(); }, (dynamic l_w) { (l_gthis.busyN = false);
l_gthis.a.say(l_w, 5); }, null); }
  dynamic look() { dynamic l_gthis = this;
this.a.touch();
dynamic l_me = hxField(this.sess, 'seat');
dynamic l_l = this.log();
dynamic l_last = ((l_l.length > 0) ? hxGet(l_l, (l_l.length - 1)) : null);
dynamic l_win = ((hxField(this.st, 'win') == null) ? (-1) : hxField(this.st, 'win'));
if ((l_win >= 0)) { { (this.over = true);
this.a.sound(((l_win == l_me) ? 'success' : 'good'), null);
if ((l_win == l_me)) { this.a.confetti(); }
dynamic l_o = this.sec((1 - l_me));
this.a.show(((l_win == l_me) ? '🎉' : '🙂'), this.a.T(((l_win == l_me) ? 'You guessed it! You won the game!' : 'Your friend guessed your person. Well played!'), null), ((l_o >= 0) ? hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Your friend’s person was', null), ': '), hxGet(hxGet(kg_WhoTwo.WHO, l_o), 0)), ' '), this.a.T(hxGet(hxGet(kg_WhoTwo.WHO, l_o), 1), null)) : ''), <dynamic>[<String, dynamic>{'t': this.a.T('Play again', null), 'f': () { l_gthis.a.shut();
(l_gthis.over = false);
dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false); }
(l_gthis.down0 = l_g);
l_gthis.send((dynamic l_c) { dynamic l_t0 = ((hxField(l_c, 't0') == null) ? 0 : hxField(l_c, 't0'));
dynamic l_n = ((hxField(l_c, 'n') == null) ? 1 : hxField(l_c, 'n'));
(hxPut(l_c, 'sec', <String, dynamic>{}));
(hxPut(l_c, 'log', <dynamic>[]));
(hxPut(l_c, 't', (1 - l_t0)));
(hxPut(l_c, 't0', (1 - l_t0)));
(hxPut(l_c, 'win', (-1)));
(hxPut(l_c, 'n', (l_n + 1))); }); }, 'main': true}, <String, dynamic>{'t': this.a.T('Choose again', null), 'f': this.setup, 'main': false}], this.setup, null);
return null; } }
if ((((((this.sec(l_me) >= 0) && (l_last != null)) && (hxField(l_last, 'a') == null)) && (hxField(l_last, 'g') == null)) && (hxField(l_last, 's') != l_me))) { { dynamic l_an; l_an = (dynamic l_v) { return () { l_gthis.a.shut();
l_gthis.send((dynamic l_c__1) { dynamic l_L = hxField(l_c__1, 'log');
dynamic l_x = hxGet(l_L, (l_L.length - 1));
if ((hxField(l_x, 'a') == null)) { { (hxPut(l_x, 'a', l_v));
(hxPut(l_c__1, 't', l_me)); } } }); }; };
this.a.show('❓', hxAdd(this.a.T('Your friend asks', null), ':'), hxField(l_last, 'q'), <dynamic>[<String, dynamic>{'t': hxAdd('👍 ', this.a.T('Yes', null)), 'f': l_an('yes'), 'main': true}, <String, dynamic>{'t': hxAdd('👎 ', this.a.T('No', null)), 'f': l_an('no'), 'main': false}, <String, dynamic>{'t': hxAdd('🤷 ', this.a.T('I don’t know', null)), 'f': l_an('dk'), 'main': false}], null, null); } } }
  dynamic leave() { this.net.stop(); }
  dynamic idle(dynamic l_dt) { this.net.step(l_dt); }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
{ dynamic l_g = 0;
while ((l_g < 24)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_w = ((hxGet(this.down0, l_i) == true) ? 1.0 : 0.0);
if ((hxGet(this.fl, l_i) != l_w)) { { (hxSet(this.fl, l_i, kg_U.clamp((hxGet(this.fl, l_i) + ((((l_w > hxGet(this.fl, l_i)) ? 1 : (-1)) * l_dt) * 5)), 0, 1)));
(l_m = true); } } } }
return l_m; }
  dynamic help() { return this.a.T('Tap a card to turn it down when it cannot be the person.', null); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.shade(0, 0, l_w, l_h, 0, (-12685666), (-15456193));
if ((!(this.on == true) && !(this.local == true))) { return null; }
dynamic l_tp = (this.a.top + 54);
dynamic l_bt = (this.a.bottom + 10);
dynamic l_line = '';
dynamic l_me = ((this.on == true) ? hxField(this.sess, 'seat') : 0);
dynamic l_choose = ((this.on == true) && (this.sec(l_me) < 0));
dynamic l_l = ((this.on == true) ? this.log() : <dynamic>[]);
dynamic l_last = ((l_l.length > 0) ? hxGet(l_l, (l_l.length - 1)) : null);
dynamic l_mine = (((((this.on == true) && !(l_choose == true)) && (this.sec((1 - l_me)) >= 0)) && (hxField(this.st, 't') == l_me)) && !(((l_last != null) && (hxField(l_last, 'a') == null)) && (hxField(l_last, 's') == l_me)));
if ((this.local == true)) { (l_line = this.a.T('Tap a card to turn it down when it cannot be the person.', null)); } else { if ((l_choose == true)) { (l_line = this.a.T('Choose your secret person: your friend will try to guess who it is.', null)); } else { if ((this.sec((1 - l_me)) < 0)) { (l_line = hxAdd(hxAdd(this.a.T('Waiting for your friend to choose a person…', null), '  🌐 '), kg_Net.two(hxField(this.sess, 'code')))); } else { if ((this.guess == true)) { (l_line = this.a.T('Tap the person you think it is.', null)); } else { if ((l_mine == true)) { (l_line = this.a.T('Your turn: ask a question that can be answered yes or no.', null)); } else { (l_line = this.a.T(((((l_last != null) && (hxField(l_last, 'a') == null)) && (hxField(l_last, 's') == l_me)) ? 'Waiting for your friend’s answer…' : 'Waiting for your friend’s question…'), null)); } } } } }
dynamic l_lw = (l_w - 76);
dynamic l_ph = this.p.para(l_line, 0, 0, l_lw, 15, (-1), true, 0, false);
if ((this.a.sayT <= 0)) { this.p.para(l_line, ((this.a.rtl == true) ? 62 : 12), ((this.a.top + 26) - (l_ph / 2)), l_lw, 15, (-1), true, 0, true); }
if (((this.on == true) && !(l_choose == true))) { { dynamic l_s = hxGet(kg_WhoTwo.WHO, this.sec(l_me));
this.a.txt(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Your secret person', null), ': '), hxGet(l_s, 0)), ' '), this.a.T(hxGet(l_s, 1), null)), (l_w / 2), (l_tp + 10), 15, (-868018), true, 0, (l_w - 24));
(l_tp = (l_tp + 26));
dynamic l_sh = HxArr.slice(l_l, (-3), null);
{ dynamic l_g = 0;
while ((l_g < l_sh.length)) { dynamic l_x = hxGet(l_sh, l_g);
(l_g = l_g + 1);
dynamic l_t = hxAdd(hxAdd(hxAdd(((hxField(l_x, 's') == l_me) ? this.a.T('You', null) : this.net.friend()), ': '), ((hxField(l_x, 'g') != null) ? hxAdd(hxAdd(hxAdd(this.a.T('Is it', null), ' '), this.a.T(hxGet(hxGet(kg_WhoTwo.WHO, hxField(l_x, 'g')), 1), null)), '?') : hxField(l_x, 'q'))), ((hxField(l_x, 'a') == null) ? '' : hxAdd(' → ', ((hxField(l_x, 'a') == 'yes') ? this.a.T('Yes', null) : ((hxField(l_x, 'a') == 'right') ? '✓' : ((hxField(l_x, 'a') == 'dk') ? this.a.T('I don’t know', null) : this.a.T('No', null)))))));
this.a.box(10, l_tp, (l_w - 20), 26, 8, ((hxField(l_x, 's') == l_me) ? 1157627903 : 1156759886));
this.a.txt(l_t, (l_w / 2), (l_tp + 13), 14, (-1), false, 0, (l_w - 36));
(l_tp = (l_tp + 30)); } } } }
if (((l_mine == true) && !(this.busyN == true))) { { dynamic l_bw = kg_U.min(((l_w - 30) / 2), 260);
(l_bt = (l_bt + 54));
if ((this.guess == true)) { this.a.btn(this.a.T('Back', null), ((l_w / 2) - (l_bw / 2)), ((l_h - this.a.bottom) - 54), l_bw, 46, () { (l_gthis.guess = false); }, false, null); } else { { this.a.btn(hxAdd('❓ ', this.a.T('Ask', null)), (((l_w / 2) - l_bw) - 5), ((l_h - this.a.bottom) - 54), l_bw, 46, () { l_gthis.a.type(l_gthis.a.T('Was this person a king?', null), '', 120, (dynamic l_t__1) { if ((l_t__1 != '')) { l_gthis.send((dynamic l_c) { HxArr.push(hxField(l_c, 'log'), <String, dynamic>{'s': l_me, 'q': l_t__1}); }); } }, null); }, null, null);
this.a.btn(hxAdd('🎯 ', this.a.T('I know who it is!', null)), ((l_w / 2) + 5), ((l_h - this.a.bottom) - 54), l_bw, 46, () { (l_gthis.guess = true); }, false, null); } } } } else { if ((((this.on == true) && !(l_choose == true)) && (this.sec((1 - l_me)) < 0))) { { (l_bt = (l_bt + 54));
this.a.btn(hxAdd('📤 ', this.a.T('Send the link', null)), ((l_w / 2) - 110), ((l_h - this.a.bottom) - 54), 220, 46, () { l_gthis.net.share('whoami2', hxField(l_gthis.sess, 'code')); }, false, null); } } }
dynamic l_ah = ((l_h - l_tp) - l_bt);
dynamic l_cols = ((l_w > l_h) ? 8 : 4);
dynamic l_rows = hxInt((24 / l_cols));
dynamic l_cw = kg_U.min(((l_w - 12) / l_cols), 170);
dynamic l_chh = kg_U.min((l_ah / l_rows), (l_cw * 1.15));
dynamic l_x0 = ((l_w - (l_cw * l_cols)) / 2);
dynamic l_y0 = (l_tp + ((l_ah - (l_chh * l_rows)) / 2));
{ dynamic l_g__1 = 0;
while ((l_g__1 < 24)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_x__1 = (l_x0 + ((hxMod(l_i, l_cols) + 0.5) * l_cw));
dynamic l_y = (l_y0 + ((hxInt((l_i / l_cols)) + 0.5) * l_chh));
dynamic l_f = (((l_choose == true) || (this.guess == true)) ? 0.0 : hxGet(this.fl, l_i));
dynamic l_W = (l_cw - 8);
dynamic l_H = (l_chh - 8);
this.p.save();
this.p.move(l_x__1, (l_y + ((l_H * 0.36) * l_f)));
this.p.scale(1, (1 - (l_f * 0.72)));
this.a.box(((-l_W) / 2), (((-l_H) / 2) + 4), l_W, l_H, 12, 1140850688);
this.a.shade(((-l_W) / 2), ((-l_H) / 2), l_W, l_H, 12, ((l_f > 0.5) ? (-9732976) : (-1041)), ((l_f > 0.5) ? (-11904404) : (-991044)));
if ((l_f < 0.5)) { { this.a.txt(hxGet(hxGet(kg_WhoTwo.WHO, l_i), 0), 0, ((-l_H) * 0.13), (kg_U.min(l_W, l_H) * 0.42), (-14016707), null, null, null);
this.a.txt(this.a.T(hxGet(hxGet(kg_WhoTwo.WHO, l_i), 1), null), 0, (l_H * 0.33), 14, (-14016707), true, 0, (l_W - 8)); } }
this.p.restore();
if ((l_f >= 0.5)) { this.a.txt(this.a.T(hxGet(hxGet(kg_WhoTwo.WHO, l_i), 1), null), l_x__1, (l_y + (l_H * 0.36)), 11, (-855638017), false, 0, (l_W - 8)); }
dynamic l_k = l_i;
this.a.spot((l_x__1 - (l_W / 2)), (l_y - (l_H / 2)), l_W, l_H, () { l_gthis.tapc(l_k); }); } } }
  dynamic tapc(dynamic l_i) { dynamic l_gthis = this;
if ((this.busyN == true)) { return null; }
if (((this.on == true) && (this.sec(hxField(this.sess, 'seat')) < 0))) { { this.a.sound('good', null);
this.send((dynamic l_c) { HxReflect.setField(hxField(l_c, 'sec'), hxAdd('', hxField(l_gthis.sess, 'seat')), l_i); });
return null; } }
if (((this.on == true) && (this.guess == true))) { { (this.guess = false);
dynamic l_me = hxField(this.sess, 'seat');
this.send((dynamic l_c__1) { dynamic l_s = kg_Net.at(hxField(l_c__1, 'sec'), (1 - l_me));
dynamic l_ok = (l_s == l_i);
HxArr.push(hxField(l_c__1, 'log'), <String, dynamic>{'s': l_me, 'g': l_i, 'a': ((l_ok == true) ? 'right' : 'wrong')});
if ((l_ok == true)) { (hxPut(l_c__1, 'win', l_me)); } else { (hxPut(l_c__1, 't', (1 - l_me))); } });
return null; } }
(hxSet(this.down0, l_i, !(hxGet(this.down0, l_i) == true)));
this.a.sound('flip', null); }
  void nw_kg_WhoTwo(dynamic l_a) { nw_kg_Game(l_a);
(this.net = (kg_Net()..nw_kg_Net(l_a))); }
}
class kg_WordB extends kg_Game {
  static dynamic N = 13;
  static dynamic VAL = (() { { dynamic l_g = HxStringMap();
l_g.set('a', 1);
l_g.set('b', 3);
l_g.set('c', 3);
l_g.set('d', 2);
l_g.set('e', 1);
l_g.set('f', 4);
l_g.set('g', 2);
l_g.set('h', 4);
l_g.set('i', 1);
l_g.set('j', 8);
l_g.set('k', 5);
l_g.set('l', 1);
l_g.set('m', 3);
l_g.set('n', 1);
l_g.set('o', 1);
l_g.set('p', 3);
l_g.set('q', 10);
l_g.set('r', 1);
l_g.set('s', 1);
l_g.set('t', 1);
l_g.set('u', 1);
l_g.set('v', 4);
l_g.set('w', 4);
l_g.set('x', 8);
l_g.set('y', 4);
l_g.set('z', 10);
l_g.set('?', 0);
return l_g; } })();
  static dynamic CNT = 'aaaaaaabbccdddeeeeeeeeeeffgghhiiiiiiijklllmmnnnnnooooooppqrrrrrssssstttttuuuvwwxyyz??';
  static dynamic BON = kg_WordB.bon();
  static dynamic bon() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = 169;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, 0); } }
dynamic l_m = l_g;
{ dynamic l_g__3 = 0;
dynamic l_g__4 = <dynamic>[<dynamic>[0, 0, 4], <dynamic>[0, 6, 4], <dynamic>[1, 1, 3], <dynamic>[2, 2, 3], <dynamic>[3, 3, 3], <dynamic>[1, 5, 2], <dynamic>[5, 5, 2], <dynamic>[0, 3, 1], <dynamic>[2, 6, 1], <dynamic>[4, 6, 1], <dynamic>[3, 0, 1]];
while ((l_g__3 < l_g__4.length)) { dynamic l_x = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_r = hxGet(l_x, 0);
dynamic l_c = hxGet(l_x, 1);
dynamic l_e = 12;
{ { dynamic l_q_0 = l_r;
dynamic l_q_1 = l_c;
if ((hxGet(l_m, ((l_q_0 * 13) + l_q_1)) == 0)) { (hxSet(l_m, ((l_q_0 * 13) + l_q_1), hxGet(l_x, 2))); } }
{ dynamic l_q_0__1 = l_c;
dynamic l_q_1__1 = l_r;
if ((hxGet(l_m, ((l_q_0__1 * 13) + l_q_1__1)) == 0)) { (hxSet(l_m, ((l_q_0__1 * 13) + l_q_1__1), hxGet(l_x, 2))); } }
{ dynamic l_q_0__2 = (l_e - l_r);
dynamic l_q_1__2 = l_c;
if ((hxGet(l_m, ((l_q_0__2 * 13) + l_q_1__2)) == 0)) { (hxSet(l_m, ((l_q_0__2 * 13) + l_q_1__2), hxGet(l_x, 2))); } }
{ dynamic l_q_0__3 = l_c;
dynamic l_q_1__3 = (l_e - l_r);
if ((hxGet(l_m, ((l_q_0__3 * 13) + l_q_1__3)) == 0)) { (hxSet(l_m, ((l_q_0__3 * 13) + l_q_1__3), hxGet(l_x, 2))); } }
{ dynamic l_q_0__4 = l_r;
dynamic l_q_1__4 = (l_e - l_c);
if ((hxGet(l_m, ((l_q_0__4 * 13) + l_q_1__4)) == 0)) { (hxSet(l_m, ((l_q_0__4 * 13) + l_q_1__4), hxGet(l_x, 2))); } }
{ dynamic l_q_0__5 = (l_e - l_c);
dynamic l_q_1__5 = l_r;
if ((hxGet(l_m, ((l_q_0__5 * 13) + l_q_1__5)) == 0)) { (hxSet(l_m, ((l_q_0__5 * 13) + l_q_1__5), hxGet(l_x, 2))); } }
{ dynamic l_q_0__6 = (l_e - l_r);
dynamic l_q_1__6 = (l_e - l_c);
if ((hxGet(l_m, ((l_q_0__6 * 13) + l_q_1__6)) == 0)) { (hxSet(l_m, ((l_q_0__6 * 13) + l_q_1__6), hxGet(l_x, 2))); } }
{ dynamic l_q_0__7 = (l_e - l_c);
dynamic l_q_1__7 = (l_e - l_r);
if ((hxGet(l_m, ((l_q_0__7 * 13) + l_q_1__7)) == 0)) { (hxSet(l_m, ((l_q_0__7 * 13) + l_q_1__7), hxGet(l_x, 2))); } } } } }
(hxSet(l_m, 84, 5));
return l_m; }
  static dynamic WC = <dynamic>[(-6237), (-4204041), (-3281984), (-800334)];
  dynamic D;
  dynamic job;
  dynamic mode = '';
  dynamic np = 2;
  dynamic b = <dynamic>[];
  dynamic bag;
  dynamic racks;
  dynamic sc;
  dynamic sw;
  dynamic hn;
  dynamic passes = 0;
  dynamic turn = 0;
  dynamic me = 0;
  dynamic log = <dynamic>[];
  dynamic pend = <dynamic>[];
  dynamic net;
  dynamic sess;
  dynamic allIn = true;
  dynamic covered = false;
  dynamic msg = '';
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic q = 0.0;
  dynamic rx = 0.0;
  dynamic ry = 0.0;
  dynamic rw = 0.0;
  dynamic grab = (-1);
  dynamic gx = 0.0;
  dynamic gy = 0.0;
  dynamic selR = (-1);
  dynamic swap = null;
  dynamic think;
  dynamic best;
  dynamic glow = <dynamic>[];
  dynamic glowT = 0.0;
  dynamic start() { dynamic l_gthis = this;
(this.over = true);
if ((this.D == null)) { { (this.job = (kg_Job()..nw_kg_Job(() { (l_gthis.D = kg_Dict.all(l_gthis.a)); })));
this.p.job(this.job); } } else { this.setup(); } }
  dynamic setup() { dynamic l_gthis = this;
this.net.stop();
(this.mode = '');
(this.over = true);
this.a.show('🧩', this.a.T('Word Builder', null), this.a.T('Who is playing?', null), <dynamic>[<String, dynamic>{'t': hxAdd('💻 ', this.a.T('Against the computer', null)), 'f': () { l_gthis.begin('cpu', 2); }, 'main': true}, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('2 players, one phone', null)), 'f': () { l_gthis.begin('pass', 2); }, 'main': false}, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('{0} players', <dynamic>[3])), 'f': () { l_gthis.begin('pass', 3); }, 'main': false}, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('{0} players', <dynamic>[4])), 'f': () { l_gthis.begin('pass', 4); }, 'main': false}, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': () { l_gthis.net.choose('words', () { l_gthis.deal(2);
(l_gthis.over = false);
return l_gthis.dump(); }, (dynamic l_s, dynamic l_d) { (l_gthis.sess = l_s);
(l_gthis.me = hxField(l_s, 'seat'));
(l_gthis.mode = 'net');
(l_gthis.over = false);
l_gthis.load(hxField(l_d, 'state'));
(l_gthis.allIn = l_gthis.seats(l_d));
l_gthis.net.watch(l_s, l_gthis.news);
if (!(l_gthis.allIn == true)) { l_gthis.code(); } }, l_gthis.setup); }, 'main': false}, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false}], this.a.quit, null); }
  dynamic seats(dynamic l_d) { { dynamic l_g = 0;
dynamic l_g__1 = this.np;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if (!(kg_Net.sat(l_d, l_i) == true)) { return false; } } }
return true; }
  dynamic code() { dynamic l_gthis = this;
this.a.show('🌐', kg_Net.two(hxField(this.sess, 'code')), hxAdd(hxAdd(this.a.T('Your friend opens this game, chooses "Play with a friend", and types the code. Or send them the link.', null), '\n\n'), this.a.T('Waiting for your friend to join…', null)), <dynamic>[<String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share('words', hxField(l_gthis.sess, 'code')); }, 'main': true}, <String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': false}], this.a.shut, null); }
  dynamic news(dynamic l_d, dynamic l_same) { if ((l_d == null)) { { this.a.say(this.a.T('This online game has ended.', null), 5);
return null; } }
dynamic l_w = this.allIn;
(this.allIn = this.seats(l_d));
if (((this.allIn == true) && !(l_w == true))) { { this.a.sound('bell', null);
this.a.shut(); } }
if ((l_same == true)) { return null; }
dynamic l_mine = (this.turn == this.me);
this.load(hxField(l_d, 'state'));
if ((hxField(hxField(l_d, 'state'), 'over') == 1)) { this.result(); } else { if ((!(l_mine == true) && (this.turn == this.me))) { this.a.sound('bell', null); } } }
  dynamic deal(dynamic l_n) { (this.np = l_n);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = 169;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, null); } }
(this.b = l_g);
(this.bag = kg_U.shuffle(HxStr.split(kg_WordB.CNT, '')));
(this.racks = <dynamic>[]);
(this.sc = <dynamic>[]);
(this.sw = <dynamic>[]);
(this.hn = <dynamic>[]);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = l_n;
while ((l_g__3 < l_g__4)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
HxArr.push(this.racks, <dynamic>[]);
this.fill(l_i__1);
HxArr.push(this.sc, 0);
HxArr.push(this.sw, 3);
HxArr.push(this.hn, ((this.a.level == 'hard') ? 1 : 3)); } }
(this.passes = 0);
(this.turn = 0);
(this.me = 0);
(this.log = <dynamic>[]);
(this.pend = <dynamic>[]); }
  dynamic fill(dynamic l_i) { while (((hxGet(this.racks, l_i).length < 7) && (this.bag.length > 0))) { HxArr.push(hxGet(this.racks, l_i), HxArr.pop(this.bag)); } }
  dynamic begin(dynamic l_m, dynamic l_n) { this.a.shut();
(this.mode = l_m);
this.deal(l_n);
(this.over = false);
(this.covered = false);
(this.allIn = true);
(this.msg = this.a.T('Put your letters on the board: the first word goes over the cross.', null)); }
  dynamic dump() { dynamic l_tmp = this.np;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = 169;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxGet(this.b, l_i) != null)) { HxArr.push(l_g, <dynamic>[hxInt((l_i / 13)), hxMod(l_i, 13), hxField(hxGet(this.b, l_i), 'ch'), ((hxField(hxGet(this.b, l_i), 'bl') == true) ? 1 : 0), hxField(hxGet(this.b, l_i), 'who'), ((hxField(hxGet(this.b, l_i), 'last') == true) ? 1 : 0)]); } } }
return <String, dynamic>{'np': l_tmp, 'b': l_g, 'bag': this.bag, 'racks': this.racks, 'scores': this.sc, 'passes': this.passes, 'turn': this.turn, 'swaps': this.sw, 'hints': this.hn, 'log': this.log, 'over': ((this.over == true) ? 1 : 0)}; }
  dynamic load(dynamic l_o) { if (((l_o == null) || (hxField(l_o, 'racks') == null))) { return null; }
(this.racks = hxField(l_o, 'racks'));
(this.np = this.racks.length);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = 169;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, null); } }
(this.b = l_g);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(l_o, 'b');
while ((l_g__3 < l_g__4.length)) { dynamic l_x = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_r = hxGet(l_x, 0);
dynamic l_c = hxGet(l_x, 1);
if (((((l_r >= 0) && (l_c >= 0)) && (l_r < 13)) && (l_c < 13))) { (hxSet(this.b, ((l_r * 13) + l_c), <String, dynamic>{'ch': HxStr.charAt(HxStd.string(hxGet(l_x, 2)), 0), 'bl': (hxGet(l_x, 3) == 1), 'who': hxGet(l_x, 4), 'last': (hxGet(l_x, 5) == 1), 'at': 0})); } } }
(this.bag = hxField(l_o, 'bag'));
(this.sc = hxField(l_o, 'scores'));
(this.passes = hxField(l_o, 'passes'));
(this.turn = hxField(l_o, 'turn'));
if ((hxField(l_o, 'swaps') != null)) { (this.sw = hxField(l_o, 'swaps')); }
if ((hxField(l_o, 'hints') != null)) { (this.hn = hxField(l_o, 'hints')); }
(this.log = ((hxField(l_o, 'log') == null) ? <dynamic>[] : hxField(l_o, 'log')));
(this.pend = <dynamic>[]);
(this.selR = (-1));
(this.swap = null); }
  dynamic name(dynamic l_i) { if ((this.mode == 'cpu')) { return this.a.T(((l_i == 0) ? 'You' : 'Computer'), null); } else { if ((this.mode == 'net')) { { if ((l_i == this.me)) { return this.a.T('You', null); } else { if ((this.np == 2)) { return this.net.friend(); } else { return hxAdd(hxAdd(this.a.T('Player', null), ' '), (l_i + 1)); } } } } else { return hxAdd(hxAdd(this.a.T('Player', null), ' '), (l_i + 1)); } } }
  dynamic can() { if (((((((this.mode != '') && !(this.over == true)) && (this.turn == this.me)) && !(this.covered == true)) && (this.allIn == true)) && (this.think == null))) { return (this.a.card == null); } else { return false; } }
  dynamic val(dynamic l_c) { return kg_WordB.VAL.get(l_c); }
  dynamic first() { { dynamic l_g = 0;
dynamic l_g__1 = this.b;
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_x != null)) { return false; } } }
return true; }
  dynamic judge(dynamic l_l) { dynamic l_gthis = this;
dynamic l_G = HxIntMap();
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_x = hxGet(l_l, l_g);
(l_g = l_g + 1);
l_G.set(((hxField(l_x, 'r') * 13) + hxField(l_x, 'c')), l_x); } }
dynamic l_at; l_at = (dynamic l_r, dynamic l_c) { if (((((l_r < 0) || (l_c < 0)) || (l_r >= 13)) || (l_c >= 13))) { return ''; }
dynamic l_k = ((l_r * 13) + l_c);
if ((hxGet(l_gthis.b, l_k) != null)) { return hxField(hxGet(l_gthis.b, l_k), 'ch'); } else { if ((l_G.exists(l_k) == true)) { return hxField(l_G.get(l_k), 'ch'); } else { return ''; } } };
dynamic l_bad; l_bad = (dynamic l_w) { return <String, dynamic>{'ok': false, 'why': l_w, 's': 0, 'ws': <dynamic>[]}; };
if ((l_l.length == 0)) { return l_bad(''); }
dynamic l_sr = true;
dynamic l_sc1 = true;
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_x__1 = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((hxField(l_x__1, 'r') != hxField(hxGet(l_l, 0), 'r'))) { (l_sr = false); }
if ((hxField(l_x__1, 'c') != hxField(hxGet(l_l, 0), 'c'))) { (l_sc1 = false); } } }
if ((!(l_sr == true) && !(l_sc1 == true))) { return l_bad(this.a.T('Put all the letters in one line.', null)); }
dynamic l_f = this.first();
dynamic l_mid = false;
dynamic l_join = false;
{ dynamic l_g__2 = 0;
while ((l_g__2 < l_l.length)) { dynamic l_x__2 = hxGet(l_l, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((hxField(l_x__2, 'r') == 6) && (hxField(l_x__2, 'c') == 6))) { (l_mid = true); }
{ { dynamic l_d_0 = 0;
dynamic l_d_1 = 1;
dynamic l_r__1 = (hxField(l_x__2, 'r') + l_d_0);
dynamic l_c__1 = (hxField(l_x__2, 'c') + l_d_1);
if ((((((l_r__1 >= 0) && (l_c__1 >= 0)) && (l_r__1 < 13)) && (l_c__1 < 13)) && (hxGet(this.b, ((l_r__1 * 13) + l_c__1)) != null))) { (l_join = true); } }
{ dynamic l_d_0__1 = 1;
dynamic l_d_1__1 = 0;
dynamic l_r__2 = (hxField(l_x__2, 'r') + l_d_0__1);
dynamic l_c__2 = (hxField(l_x__2, 'c') + l_d_1__1);
if ((((((l_r__2 >= 0) && (l_c__2 >= 0)) && (l_r__2 < 13)) && (l_c__2 < 13)) && (hxGet(this.b, ((l_r__2 * 13) + l_c__2)) != null))) { (l_join = true); } }
{ dynamic l_d_0__2 = 0;
dynamic l_d_1__2 = (-1);
dynamic l_r__3 = (hxField(l_x__2, 'r') + l_d_0__2);
dynamic l_c__3 = (hxField(l_x__2, 'c') + l_d_1__2);
if ((((((l_r__3 >= 0) && (l_c__3 >= 0)) && (l_r__3 < 13)) && (l_c__3 < 13)) && (hxGet(this.b, ((l_r__3 * 13) + l_c__3)) != null))) { (l_join = true); } }
{ dynamic l_d_0__3 = (-1);
dynamic l_d_1__3 = 0;
dynamic l_r__4 = (hxField(l_x__2, 'r') + l_d_0__3);
dynamic l_c__4 = (hxField(l_x__2, 'c') + l_d_1__3);
if ((((((l_r__4 >= 0) && (l_c__4 >= 0)) && (l_r__4 < 13)) && (l_c__4 < 13)) && (hxGet(this.b, ((l_r__4 * 13) + l_c__4)) != null))) { (l_join = true); } } } } }
if (((l_f == true) && !(l_mid == true))) { return l_bad(this.a.T('The first word goes over the cross in the middle.', null)); }
if ((!(l_f == true) && !(l_join == true))) { return l_bad(this.a.T('The word must join the words on the board.', null)); }
dynamic l_dr; if ((l_l.length == 1)) { { 
l_dr = (((l_at(hxField(hxGet(l_l, 0), 'r'), (hxField(hxGet(l_l, 0), 'c') - 1)) != '') || (l_at(hxField(hxGet(l_l, 0), 'r'), (hxField(hxGet(l_l, 0), 'c') + 1)) != '')) ? 0 : 1); } } else { l_dr = ((l_sr == true) ? 0 : 1); }
dynamic l_ws = <dynamic>[];
dynamic l_sum = <dynamic>[0];
dynamic l_word; l_word = (dynamic l_r__5, dynamic l_c__5, dynamic l_dr__1, dynamic l_dc) { while ((l_at((l_r__5 - l_dr__1), (l_c__5 - l_dc)) != '')) { (l_r__5 = (l_r__5 - l_dr__1));
(l_c__5 = (l_c__5 - l_dc)); }
dynamic l_w__1 = '';
dynamic l_s = 0;
dynamic l_m = 1;
dynamic l_n = 0;
while ((l_at(l_r__5, l_c__5) != '')) { dynamic l_k__1 = ((l_r__5 * 13) + l_c__5);
dynamic l_ch = l_at(l_r__5, l_c__5);
(l_w__1 = hxAdd(l_w__1, l_ch));
dynamic l_v; if ((hxGet(l_gthis.b, l_k__1) != null)) { { 
l_v = ((hxField(hxGet(l_gthis.b, l_k__1), 'bl') == true) ? 0 : kg_WordB.VAL.get(l_ch)); } } else { l_v = ((hxField(l_G.get(l_k__1), 'bl') == true) ? 0 : kg_WordB.VAL.get(l_ch)); }
if ((hxGet(l_gthis.b, l_k__1) == null)) { { (l_n = l_n + 1);
dynamic l_z = hxGet(kg_WordB.BON, l_k__1);
if ((l_z == 1)) { (l_v = (l_v * 2)); } else { if ((l_z == 2)) { (l_v = (l_v * 3)); } else { if (((l_z == 3) || (l_z == 5))) { (l_m = (l_m * 2)); } else { if ((l_z == 4)) { (l_m = (l_m * 3)); } } } } } }
(l_s = (l_s + l_v));
(l_r__5 = (l_r__5 + l_dr__1));
(l_c__5 = (l_c__5 + l_dc)); }
if ((l_w__1.length < 2)) { return 0; }
HxArr.push(l_ws, l_w__1);
(hxSet(l_sum, 0, (hxGet(l_sum, 0) + (l_s * l_m))));
return l_n; };
dynamic l_n__1 = l_word(hxField(hxGet(l_l, 0), 'r'), hxField(hxGet(l_l, 0), 'c'), l_dr, (1 - l_dr));
if ((l_n__1 != l_l.length)) { return l_bad(this.a.T('There is a gap between the letters.', null)); }
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_x__3 = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
l_word(hxField(l_x__3, 'r'), hxField(l_x__3, 'c'), (1 - l_dr), l_dr); } }
if ((l_ws.length == 0)) { return l_bad(this.a.T('A word has at least two letters.', null)); }
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_ws.length)) { dynamic l_w__2 = hxGet(l_ws, l_g__4);
(l_g__4 = l_g__4 + 1);
if (!(kg_Dict.has(this.D, l_w__2) == true)) { return l_bad(hxAdd(hxAdd(HxStr.toUpperCase(l_w__2), ': '), this.a.T('not in the dictionary yet.', null))); } } }
return <String, dynamic>{'ok': true, 'why': '', 's': (hxGet(l_sum, 0) + ((l_l.length == 7) ? 35 : 0)), 'ws': l_ws}; }
  dynamic moves(dynamic l_rack) { dynamic l_gthis = this;
dynamic l_out = <dynamic>[<dynamic>[]];
dynamic l_f = this.first();
dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0);
HxArr.push(l_g, 0); }
dynamic l_cnt = l_g;
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_rack.length)) { dynamic l_x = hxGet(l_rack, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_cnt__1 = l_cnt;
dynamic l_tmp = ((l_x == '?') ? 26 : (HxStr.charCodeAt(l_x, 0) - 97));
hxPost(hxGet(l_cnt__1, l_tmp), hxSet(l_cnt__1, l_tmp, hxGet(l_cnt__1, l_tmp) + 1)); } }
{ dynamic l_g__2 = 0;
while ((l_g__2 < 2)) { dynamic l_v = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
dynamic l_g__5 = 169;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_k = ((l_v == 0) ? l_i : ((hxMod(l_i, 13) * 13) + hxInt((l_i / 13))));
HxArr.push(l_g__3, ((hxGet(this.b, l_k) == null) ? '' : hxField(hxGet(this.b, l_k), 'ch'))); } }
dynamic l_B = l_g__3;
dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
dynamic l_g__8 = 169;
while ((l_g__7 < l_g__8)) { dynamic l_i__1 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
HxArr.push(l_g__6, 67108863); } }
dynamic l_ok = l_g__6;
dynamic l_g__9 = <dynamic>[];
{ dynamic l_g__10 = 0;
dynamic l_g__11 = 169;
while ((l_g__10 < l_g__11)) { dynamic l_i__2 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
HxArr.push(l_g__9, false); } }
dynamic l_an = l_g__9;
{ dynamic l_g__12 = 0;
dynamic l_g__13 = 169;
while ((l_g__12 < l_g__13)) { dynamic l_i__3 = hxPost(l_g__12, l_g__12 = l_g__12 + 1);
if ((hxGet(l_B, l_i__3) != '')) { continue; }
dynamic l_r = hxInt((l_i__3 / 13));
dynamic l_c = hxMod(l_i__3, 13);
dynamic l_u = '';
dynamic l_d = '';
dynamic l_k__1 = (l_r - 1);
while (((l_k__1 >= 0) && (hxGet(l_B, ((l_k__1 * 13) + l_c)) != ''))) { (l_u = hxAdd(hxGet(l_B, ((l_k__1 * 13) + l_c)), l_u));
(l_k__1 = l_k__1 - 1); }
(l_k__1 = (l_r + 1));
while (((l_k__1 < 13) && (hxGet(l_B, ((l_k__1 * 13) + l_c)) != ''))) { (l_d = hxAdd(l_d, hxGet(l_B, ((l_k__1 * 13) + l_c))));
(l_k__1 = l_k__1 + 1); }
if ((hxAdd(l_u, l_d) != '')) { { dynamic l_m = 0;
{ dynamic l_g__14 = 0;
while ((l_g__14 < 26)) { dynamic l_x__1 = hxPost(l_g__14, l_g__14 = l_g__14 + 1);
if ((kg_Dict.has(this.D, hxAdd(hxAdd(l_u, HxString.fromCharCode((97 + l_x__1))), l_d)) == true)) { (l_m = (l_m | hxShl(1, l_x__1))); } } }
(hxSet(l_ok, l_i__3, l_m));
(hxSet(l_an, l_i__3, true)); } }
if ((((l_c > 0) && (hxGet(l_B, (l_i__3 - 1)) != '')) || ((l_c < 12) && (hxGet(l_B, (l_i__3 + 1)) != '')))) { (hxSet(l_an, l_i__3, true)); } } }
if ((l_f == true)) { { if ((l_v == 1)) { break; }
(hxSet(l_an, 84, true)); } }
{ dynamic l_g__15 = 0;
while ((l_g__15 < 13)) { dynamic l_r__1 = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
dynamic l_put = <dynamic>[];
dynamic l_go = <dynamic>[null];
(hxSet(l_go, 0, (dynamic l_c__1, dynamic l_lo, dynamic l_w, dynamic l_touch) { if ((hxGet(l_out, 0).length > 4000)) { return null; }
dynamic l_here = ((l_c__1 < 13) ? hxGet(l_B, ((l_r__1 * 13) + l_c__1)) : '');
if (((l_c__1 < 13) && (l_here != ''))) { { dynamic l_w2 = hxAdd(l_w, l_here);
dynamic l_k__2 = kg_Dict.at(l_gthis.D, l_w2);
if (((l_k__2 < l_gthis.D.length) && (HxStr.indexOf(hxGet(l_gthis.D, l_k__2), l_w2, null) == 0))) { hxGet(l_go, 0)((l_c__1 + 1), l_k__2, l_w2, l_touch); }
return null; } }
if ((((((l_touch == true) && (l_put.length > 0)) && (l_w.length > 1)) && (l_lo < l_gthis.D.length)) && (hxGet(l_gthis.D, l_lo) == l_w))) { { dynamic l_g__16 = <dynamic>[];
{ dynamic l_g__17 = 0;
while ((l_g__17 < l_put.length)) { dynamic l_x__2 = hxGet(l_put, l_g__17);
(l_g__17 = l_g__17 + 1);
HxArr.push(l_g__16, <String, dynamic>{'r': hxField(l_x__2, 'r'), 'c': hxField(l_x__2, 'c'), 'ch': hxField(l_x__2, 'ch'), 'bl': hxField(l_x__2, 'bl'), 'ri': (-1)}); } }
dynamic l_l = l_g__16;
HxArr.push(hxGet(l_out, 0), <String, dynamic>{'w': l_w, 's': (-1), 't': l_l}); } }
if (((l_c__1 >= 13) || (l_put.length >= l_rack.length))) { return null; }
dynamic l_i__4 = ((l_r__1 * 13) + l_c__1);
dynamic l_t2 = ((l_touch == true) || (hxGet(l_an, l_i__4) == true));
{ dynamic l_g__18 = 0;
while ((l_g__18 < 26)) { dynamic l_x__3 = hxPost(l_g__18, l_g__18 = l_g__18 + 1);
dynamic l_bl = (hxGet(l_cnt, l_x__3) == 0);
if (((l_bl == true) && (hxGet(l_cnt, 26) == 0))) { continue; }
if (((hxGet(l_ok, l_i__4) & hxShl(1, l_x__3)) == 0)) { continue; }
dynamic l_ch = HxString.fromCharCode((97 + l_x__3));
dynamic l_w2__1 = hxAdd(l_w, l_ch);
dynamic l_k__3 = kg_Dict.at(l_gthis.D, l_w2__1);
if (((l_k__3 >= l_gthis.D.length) || (HxStr.indexOf(hxGet(l_gthis.D, l_k__3), l_w2__1, null) != 0))) { continue; }
(() { final t_4 = l_cnt; final u_t_4 = ((l_bl == true) ? 26 : l_x__3); final o_t_4 = hxGet(t_4, u_t_4); final n_t_4 = o_t_4 - 1; hxSet(t_4, u_t_4, n_t_4); return o_t_4; })();
HxArr.push(l_put, <String, dynamic>{'r': ((l_v == 0) ? l_r__1 : l_c__1), 'c': ((l_v == 0) ? l_c__1 : l_r__1), 'ch': l_ch, 'bl': l_bl, 'ri': (-1)});
hxGet(l_go, 0)((l_c__1 + 1), l_k__3, l_w2__1, l_t2);
HxArr.pop(l_put);
(() { final t_5 = l_cnt; final u_t_5 = ((l_bl == true) ? 26 : l_x__3); final o_t_5 = hxGet(t_5, u_t_5); final n_t_5 = o_t_5 + 1; hxSet(t_5, u_t_5, n_t_5); return o_t_5; })(); } } }));
{ dynamic l_g__19 = 0;
while ((l_g__19 < 13)) { dynamic l_c__2 = hxPost(l_g__19, l_g__19 = l_g__19 + 1);
if (((l_c__2 > 0) && (hxGet(l_B, (((l_r__1 * 13) + l_c__2) - 1)) != ''))) { continue; }
dynamic l_any = false;
dynamic l_n = 0;
dynamic l_k__4 = l_c__2;
while (((l_k__4 < 13) && (l_n < (l_rack.length + 1)))) { if ((hxGet(l_an, ((l_r__1 * 13) + l_k__4)) == true)) { { (l_any = true);
break; } }
if ((hxGet(l_B, ((l_r__1 * 13) + l_k__4)) == '')) { (l_n = l_n + 1); } else { { (l_any = true);
break; } }
(l_k__4 = l_k__4 + 1); }
if ((l_any == true)) { hxGet(l_go, 0)(l_c__2, 0, '', false); } } } } } } }
{ dynamic l_g__20 = 0;
while ((l_g__20 < hxGet(l_out, 0).length)) { dynamic l_m__1 = hxGet(hxGet(l_out, 0), l_g__20);
(l_g__20 = l_g__20 + 1);
dynamic l_j = this.judge(hxField(l_m__1, 't'));
(hxPut(l_m__1, 's', ((hxField(l_j, 'ok') == true) ? hxField(l_j, 's') : (-1)))); } }
dynamic l_out__1 = l_out;
dynamic l_g__21 = <dynamic>[];
{ dynamic l_g__22 = 0;
while ((l_g__22 < hxGet(l_out, 0).length)) { dynamic l_m__2 = hxGet(hxGet(l_out, 0), l_g__22);
(l_g__22 = l_g__22 + 1);
if ((hxField(l_m__2, 's') >= 0)) { HxArr.push(l_g__21, l_m__2); } } }
(hxSet(l_out__1, 0, l_g__21));
HxArr.sort(hxGet(l_out, 0), (dynamic l_x__4, dynamic l_y) { return (hxField(l_y, 's') - hxField(l_x__4, 's')); });
return hxGet(l_out, 0); }
  dynamic choose(dynamic l_l) { if ((l_l.length == 0)) { return null; }
if ((this.a.level == 'hard')) { return hxGet(l_l, 0); }
if ((this.a.level == 'medium')) { return kg_U.pick(HxArr.slice(l_l, hxInt((l_l.length * 0.1)), hxInt(kg_U.max(2, (l_l.length * 0.4))))); }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_m = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((hxField(l_m, 'w').length <= 5) && (hxField(l_m, 's') <= 14))) { HxArr.push(l_g, l_m); } } }
dynamic l_e = l_g;
return kg_U.pick(((l_e.length > 0) ? l_e : HxArr.slice(l_l, hxInt((l_l.length * 0.6)), null))); }
  dynamic idle(dynamic l_dt) { this.net.step(l_dt);
if (((this.job != null) && (this.job.done == true))) { { (this.job = null);
this.setup(); } } }
  dynamic step(dynamic l_dt) { dynamic l_m = false;
if ((this.glowT > 0)) { { (this.glowT = (this.glowT - l_dt));
(l_m = true); } }
{ dynamic l_g = 0;
dynamic l_g__1 = this.b;
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((l_x != null) && (hxField(l_x, 'at') > 0))) { { (hxPut(l_x, 'at', (hxField(l_x, 'at') - l_dt)));
(l_m = true); } } } }
if ((this.think != null)) { { if ((this.think.done == true)) { { (this.think = null);
if (((this.mode == 'cpu') && (this.turn == 1))) { this.computer(); } else { this.hinted(); } } }
return true; } }
if (!((l_m == true) || (this.job != null))) { return (this.grab >= 0); } else { return true; } }
  dynamic lay(dynamic l_l, dynamic l_who, dynamic l_pts, dynamic l_ws) { { dynamic l_g = 0;
dynamic l_g__1 = this.b;
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_x != null)) { (hxPut(l_x, 'last', false)); } } }
dynamic l_o = HxArr.copy(l_l);
HxArr.sort(l_o, (dynamic l_x__1, dynamic l_y) { if ((hxField(l_x__1, 'r') != hxField(l_y, 'r'))) { return (hxField(l_x__1, 'r') - hxField(l_y, 'r')); } else { return (hxField(l_x__1, 'c') - hxField(l_y, 'c')); } });
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_o.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
(hxSet(this.b, ((hxField(hxGet(l_o, l_i), 'r') * 13) + hxField(hxGet(l_o, l_i), 'c')), <String, dynamic>{'ch': hxField(hxGet(l_o, l_i), 'ch'), 'bl': hxField(hxGet(l_o, l_i), 'bl'), 'who': l_who, 'last': true, 'at': (((l_who == this.me) && (this.mode != 'cpu')) ? 0 : (0.5 + (l_i * 0.18)))})); } }
(hxSet(this.sc, l_who, (hxGet(this.sc, l_who) + l_pts)));
HxArr.push(this.log, <dynamic>[l_who, HxStr.toUpperCase(HxArr.join(l_ws, ', ')), l_pts, l_ws]);
(this.passes = 0);
this.a.sound('good', null);
(this.msg = hxAdd(hxAdd(hxAdd(hxAdd(this.name(l_who), ': '), HxStr.toUpperCase(hxGet(l_ws, 0))), ' +'), l_pts)); }
  dynamic submit() { if (!(this.can() == true)) { return null; }
dynamic l_j = this.judge(this.pend);
if (!(hxField(l_j, 'ok') == true)) { { (this.msg = hxField(l_j, 'why'));
this.a.sound('miss', null);
return null; } }
this.lay(this.pend, this.me, hxField(l_j, 's'), hxField(l_j, 'ws'));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.pend;
while ((l_g__1 < l_g__2.length)) { dynamic l_x = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxField(l_x, 'ri')); } }
dynamic l_u = l_g;
dynamic l_tmp = this.racks;
dynamic l_tmp__1 = this.me;
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxGet(this.racks, this.me).length;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
if ((HxArr.indexOf(l_u, l_i, null) < 0)) { HxArr.push(l_g__3, hxGet(hxGet(this.racks, this.me), l_i)); } } }
(hxSet(l_tmp, l_tmp__1, l_g__3));
(this.pend = <dynamic>[]);
(this.selR = (-1));
this.fill(this.me);
if (((hxGet(this.racks, this.me).length == 0) && (this.bag.length == 0))) { { this.finish(this.me);
return null; } }
this.next(); }
  dynamic next() { dynamic l_gthis = this;
(this.turn = hxMod((this.turn + 1), this.np));
(this.pend = <dynamic>[]);
(this.selR = (-1));
(this.swap = null);
if ((this.mode == 'cpu')) { { if ((this.turn == 1)) { this.thinkNow(); } } } else { if ((this.mode == 'pass')) { { (this.me = this.turn);
(this.covered = true);
this.a.show(hxGet(<dynamic>['1️⃣', '2️⃣', '3️⃣', '4️⃣'], this.me), this.name(this.me), hxAdd(hxAdd(this.msg, '\n\n'), this.a.T('Your letters stay hidden until you are ready.', null)), <dynamic>[<String, dynamic>{'t': this.a.T('I am ready', null), 'f': () { (l_gthis.covered = false);
l_gthis.a.shut(); }, 'main': true}], null, null); } } else { this.send(); } } }
  dynamic send() { dynamic l_gthis = this;
this.net.put(this.sess, this.dump(), () {  }, (dynamic l_d) { l_gthis.load(hxField(l_d, 'state'));
l_gthis.a.say(l_gthis.a.T('Your friend played first. Here is the board now.', null), null); }, (dynamic l_w) { l_gthis.a.say(l_w, 5); }); }
  dynamic thinkNow() { dynamic l_gthis = this;
dynamic l_r = hxGet(this.racks, this.turn);
(this.think = (kg_Job()..nw_kg_Job(() { dynamic l_gthis__1 = l_gthis;
dynamic l_tmp = l_gthis.moves(l_r);
(l_gthis.best = l_gthis__1.choose(l_tmp)); })));
this.p.job(this.think); }
  dynamic computer() { if ((this.best == null)) { { if (((this.bag.length >= 7) && (hxGet(this.sw, 1) > 0))) { { hxPost(hxGet(this.sw, 1), hxSet(this.sw, 1, hxGet(this.sw, 1) - 1));
dynamic l_o = HxArr.splice(hxGet(this.racks, 1), 0, 3);
(this.bag = kg_U.shuffle(HxArr.concat(this.bag, l_o)));
this.fill(1);
(this.passes = 0);
(this.msg = hxAdd(this.name(1), ': 🔄'));
HxArr.push(this.log, <dynamic>[1, 'swapped 3 letters', 0, <dynamic>[]]); } } else { { hxPost(this.passes, this.passes = this.passes + 1);
(this.msg = hxAdd(hxAdd(this.name(1), ' '), this.a.T('passed.', null)));
if ((this.passes >= (2 * this.np))) { { this.finish((-1));
return null; } } } }
(this.turn = 0);
return null; } }
this.lay(hxField(this.best, 't'), 1, hxField(this.best, 's'), <dynamic>[hxField(this.best, 'w')]);
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.best, 't');
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
HxArr.remove(hxGet(this.racks, 1), ((hxField(l_x, 'bl') == true) ? '?' : hxField(l_x, 'ch'))); } }
this.fill(1);
if (((hxGet(this.racks, 1).length == 0) && (this.bag.length == 0))) { { this.finish(1);
return null; } }
(this.turn = 0); }
  dynamic pass() { if (!(this.can() == true)) { return null; }
(this.pend = <dynamic>[]);
hxPost(this.passes, this.passes = this.passes + 1);
HxArr.push(this.log, <dynamic>[this.me, 'passed', 0, <dynamic>[]]);
(this.msg = hxAdd(hxAdd(this.name(this.me), ' '), this.a.T('passed.', null)));
if ((this.passes >= (2 * this.np))) { this.finish((-1)); } else { this.next(); } }
  dynamic hint() { dynamic l_gthis = this;
if (!(this.can() == true)) { return null; }
if ((hxGet(this.hn, this.me) <= 0)) { { (this.msg = this.a.T('No hints left in this game.', null));
return null; } }
(this.pend = <dynamic>[]);
dynamic l_r = hxGet(this.racks, this.me);
(this.think = (kg_Job()..nw_kg_Job(() { dynamic l_l = l_gthis.moves(l_r);
dynamic l_tmp = ((l_l.length == 0) ? null : hxGet(l_l, ((l_gthis.a.level == 'easy') ? 0 : hxInt((l_l.length * 0.15)))));
(l_gthis.best = l_tmp); })));
this.p.job(this.think); }
  dynamic hinted() { if ((this.best == null)) { { (this.msg = this.a.T(((hxGet(this.sw, this.me) > 0) ? 'No word fits. Try swapping some letters.' : 'No word fits. You can pass.'), null));
return null; } }
hxPost(hxGet(this.hn, this.me), hxSet(this.hn, this.me, hxGet(this.hn, this.me) - 1));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.best, 't');
while ((l_g__1 < l_g__2.length)) { dynamic l_x = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, ((hxField(l_x, 'r') * 13) + hxField(l_x, 'c'))); } }
(this.glow = l_g);
(this.glowT = 8);
(this.msg = hxAdd(hxAdd(hxAdd(hxAdd('💡 ', HxStr.toUpperCase(hxField(this.best, 'w'))), ' (+'), hxField(this.best, 's')), ')')); }
  dynamic doSwap() { if ((this.swap == null)) { { if (!(this.can() == true)) { return null; }
if ((hxGet(this.sw, this.me) <= 0)) { { (this.msg = this.a.T('You have used all your swaps in this game.', null));
return null; } }
if ((this.bag.length < 7)) { { (this.msg = this.a.T('There are not enough tiles left in the bag to swap.', null));
return null; } }
(this.pend = <dynamic>[]);
(this.selR = (-1));
(this.swap = <dynamic>[]);
(this.msg = this.a.T('Tap the letters to swap, then tap Swap again. It uses your turn.', null));
return null; } }
if ((this.swap.length == 0)) { { (this.swap = null);
(this.msg = '');
return null; } }
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.swap;
while ((l_g__1 < l_g__2.length)) { dynamic l_i = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxGet(hxGet(this.racks, this.me), l_i)); } }
dynamic l_o = l_g;
dynamic l_tmp = this.racks;
dynamic l_tmp__1 = this.me;
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxGet(this.racks, this.me).length;
while ((l_g__4 < l_g__5)) { dynamic l_i__1 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
if ((HxArr.indexOf(this.swap, l_i__1, null) < 0)) { HxArr.push(l_g__3, hxGet(hxGet(this.racks, this.me), l_i__1)); } } }
(hxSet(l_tmp, l_tmp__1, l_g__3));
this.fill(this.me);
(this.bag = kg_U.shuffle(HxArr.concat(this.bag, l_o)));
hxPost(hxGet(this.sw, this.me), hxSet(this.sw, this.me, hxGet(this.sw, this.me) - 1));
(this.passes = 0);
(this.swap = null);
HxArr.push(this.log, <dynamic>[this.me, hxAdd(hxAdd('swapped ', l_o.length), ' letters'), 0, <dynamic>[]]);
(this.msg = hxAdd(hxAdd(this.name(this.me), ': 🔄 '), l_o.length));
this.a.sound('shuffle', null);
this.next(); }
  dynamic finish(dynamic l_who) { (this.over = true);
dynamic l_all = 0;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.racks;
while ((l_g__1 < l_g__2.length)) { dynamic l_r = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_s = 0;
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_r.length)) { dynamic l_x = hxGet(l_r, l_g__3);
(l_g__3 = l_g__3 + 1);
(l_s = (l_s + kg_WordB.VAL.get(l_x))); } }
(l_all = (l_all + l_s));
HxArr.push(l_g, l_s); } }
dynamic l_lf = l_g;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.np;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
(hxSet(this.sc, l_i, (hxGet(this.sc, l_i) - hxGet(l_lf, l_i)))); } }
if ((l_who >= 0)) { (hxSet(this.sc, l_who, (hxGet(this.sc, l_who) + (l_all - hxGet(l_lf, l_who))))); }
if ((this.mode == 'net')) { this.send(); }
this.result(); }
  dynamic result() { dynamic l_gthis = this;
(this.over = true);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.np;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, l_i); } }
dynamic l_o = l_g;
HxArr.sort(l_o, (dynamic l_x, dynamic l_y) { return (hxGet(l_gthis.sc, l_y) - hxGet(l_gthis.sc, l_x)); });
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.np;
while ((l_g__4 < l_g__5)) { dynamic l_k = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
HxArr.push(l_g__3, hxAdd(hxAdd(hxAdd(hxAdd(hxGet(<dynamic>['🥇', '🥈', '🥉', '4.'], l_k), ' '), this.name(hxGet(l_o, l_k))), ': '), hxGet(this.sc, hxGet(l_o, l_k)))); } }
dynamic l_t = HxArr.join(l_g__3, '\n');
dynamic l_tie = (hxGet(this.sc, hxGet(l_o, 0)) == hxGet(this.sc, hxGet(l_o, 1)));
dynamic l_won = (hxGet(l_o, 0) == this.me);
if (((this.mode == 'cpu') && !(l_tie == true))) { { if ((l_won == true)) { this.a.won(l_t, null, null); } else { this.a.lost(l_t, '🙂', 'The computer won this time. Well played!'); }
return null; } }
this.a.sound('success', null);
this.a.confetti();
this.a.after(1, () { l_gthis.a.show(((l_tie == true) ? '🤝' : '🎉'), ((l_tie == true) ? l_gthis.a.T('A draw! Well played.', null) : (((l_gthis.mode == 'net') && (l_won == true)) ? l_gthis.a.T('You won the game!', null) : hxAdd(hxAdd(l_gthis.name(hxGet(l_o, 0)), ' '), l_gthis.a.T('wins the game!', null)))), l_t, <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Play again', null), 'f': l_gthis.setup, 'main': true}, <String, dynamic>{'t': hxAdd('🎮 ', l_gthis.a.T('All games', null)), 'f': l_gthis.a.quit, 'main': false}], l_gthis.a.shut, null); }); }
  dynamic mean(dynamic l_w) { dynamic l_gthis = this;
dynamic l_look; l_look = (dynamic l_x) { dynamic l_d = l_gthis.a.json(hxAdd(hxAdd('mean/', HxStr.charAt(l_x, 0)), '.json'));
if ((l_d == null)) { return null; } else { return HxReflect.field(l_d, l_x); } };
dynamic l_m = l_look(l_w);
dynamic l_t = HxStr.toUpperCase(l_w);
if (((l_m != null) && (HxStr.charAt(l_m, 0) == '@'))) { { dynamic l_bs = HxStr.substr(l_m, 1, null);
(l_t = hxAdd(l_t, hxAdd(hxAdd(' (', HxStr.toUpperCase(l_bs)), ')')));
(l_m = l_look(l_bs)); } }
return hxAdd(hxAdd(l_t, '\n'), (((l_m == null) || (l_m == '')) ? this.a.T('We do not have the meaning of this word yet.', null) : l_m)); }
  dynamic words() { dynamic l_l = <dynamic>[];
dynamic l_i = this.log.length;
while ((((l_i = l_i - 1) >= 0) && (l_l.length < 14))) { dynamic l_x = hxGet(this.log, l_i);
dynamic l_pts = hxGet(l_x, 2);
dynamic l_who = hxGet(l_x, 0);
HxArr.push(l_l, hxAdd(hxAdd(hxAdd(this.name(l_who), ': '), HxStd.string(hxGet(l_x, 1))), ((l_pts > 0) ? hxAdd(hxAdd(' (+', l_pts), ')') : ''))); }
this.a.show('📜', this.a.T('Words played', null), ((l_l.length == 0) ? '–' : HxArr.join(l_l, '\n')), <dynamic>[<String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': true}], this.a.shut, null); }
  dynamic menu() { dynamic l_gthis = this;
if ((this.mode == '')) { return <dynamic>[]; } else { return <dynamic>[<String, dynamic>{'t': hxAdd('📜 ', this.a.T('Words played', null)), 'f': this.words}, <String, dynamic>{'t': hxAdd('⏭ ', this.a.T('Pass', null)), 'f': () { l_gthis.a.shut();
l_gthis.pass(); }}, <String, dynamic>{'t': hxAdd('↩ ', this.a.T('Choose again', null)), 'f': this.setup}]; } }
  dynamic help() { return this.a.T('Put letters on the board to make words, across or down. Every word must join the others. Using all 7 letters at once earns 35 more points. Tap a word on the board to read what it means.', null); }
  dynamic leave() { this.net.stop(); }
  dynamic tile(dynamic l_x, dynamic l_y, dynamic l_z, dynamic l_ch, dynamic l_bl, dynamic l_c) { this.a.box((l_x + 1), (l_y + (l_z * 0.07)), l_z, l_z, (l_z * 0.16), 1711276032);
this.a.shade(l_x, l_y, l_z, l_z, (l_z * 0.16), kg_U.mixC(l_c, (-1), 0.35), l_c);
if ((l_ch != '?')) { this.a.txt(HxStr.toUpperCase(l_ch), (l_x + (l_z * 0.46)), (l_y + (l_z * 0.48)), (l_z * 0.58), (-14016707), true, null, null); } else { this.a.txt('★', (l_x + (l_z / 2)), (l_y + (l_z / 2)), (l_z * 0.5), (-7710185), true, null, null); }
if ((!(l_bl == true) && (l_ch != '?'))) { this.a.txt(hxAdd('', kg_WordB.VAL.get(l_ch)), (l_x + (l_z * 0.82)), (l_y + (l_z * 0.8)), (l_z * 0.24), (-9811414), true, null, null); } }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.shade(0, 0, l_w, l_h, 0, (-13800613), (-15717595));
if ((this.mode == '')) { { if ((this.job != null)) { this.a.txt(this.a.T('Opening the dictionary…', null), (l_w / 2), (l_h / 2), 18, (-1), true, null, null); }
return null; } }
dynamic l_wide = (l_w > l_h);
dynamic l_side = ((l_wide == true) ? kg_U.max(250, (l_w * 0.36)) : 0.0);
dynamic l_tp = (this.a.top + 54);
dynamic l_pw = ((l_w - 62) / this.np);
{ dynamic l_g = 0;
dynamic l_g__1 = this.np;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_on = ((this.turn == l_i) && !(this.over == true));
dynamic l_x = (6 + (l_i * l_pw));
this.a.box(l_x, (this.a.top + 8), (l_pw - 5), 38, 12, ((l_on == true) ? (-3121) : 1157627903));
this.a.disc((l_x + 14), (this.a.top + 27), 6, hxGet(kg_WordB.WC, l_i));
this.a.txt(hxAdd(hxAdd(this.name(l_i), ' '), hxGet(this.sc, l_i)), ((l_x + (l_pw / 2)) + 6), (this.a.top + 27), 14, ((l_on == true) ? (-14016707) : (-1)), true, 0, (l_pw - 34)); } }
dynamic l_S = kg_U.min(((l_w - l_side) - 12), (((l_h - l_tp) - this.a.bottom) - ((l_wide == true) ? 10 : 190)));
(this.q = (l_S / 13));
(this.bx = ((l_wide == true) ? (6 + ((((l_w - l_side) - 12) - l_S) / 2)) : ((l_w - l_S) / 2)));
(this.by = l_tp);
this.a.box((this.bx - 4), (this.by - 4), (l_S + 8), (l_S + 8), 8, (-15056072));
{ dynamic l_g__2 = 0;
dynamic l_g__3 = 169;
while ((l_g__2 < l_g__3)) { dynamic l_i__1 = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_x__1 = (this.bx + (hxMod(l_i__1, 13) * this.q));
dynamic l_y = (this.by + (hxInt((l_i__1 / 13)) * this.q));
dynamic l_z = hxGet(kg_WordB.BON, l_i__1);
this.a.box((l_x__1 + 0.7), (l_y + 0.7), (this.q - 1.4), (this.q - 1.4), 3, hxGet(<dynamic>[(-1449009), (-5647384), (-11562044), (-1001564), (-2528686), (-868018)], l_z));
if (((hxGet(this.b, l_i__1) == null) && (l_z > 0))) { this.a.txt(((l_z == 5) ? '✝' : hxGet(<dynamic>['', '2L', '3L', '2W', '3W'], l_z)), (l_x__1 + (this.q / 2)), (l_y + (this.q / 2)), (this.q * 0.36), (((l_z == 2) || (l_z == 4)) ? (-1) : (-11911332)), true, null, null); }
if (((this.glowT > 0) && (HxArr.indexOf(this.glow, l_i__1, null) >= 0))) { this.a.edge((l_x__1 + 1), (l_y + 1), (this.q - 2), (this.q - 2), 4, kg_U.al((-16726934), (0.5 + (0.5 * HxMath.sin((this.a.now * 8))))), 3); } } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = 169;
while ((l_g__4 < l_g__5)) { dynamic l_i__2 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
if ((hxGet(this.b, l_i__2) != null)) { { dynamic l_t = hxGet(this.b, l_i__2);
dynamic l_f = ((hxField(l_t, 'at') > 0) ? kg_U.clamp((1 - (hxField(l_t, 'at') / 0.3)), 0, 1) : 1.0);
if ((l_f > 0)) { { dynamic l_z__1 = ((this.q - 1.5) * (1.6 - (0.6 * l_f)));
this.p.save();
this.p.alpha(l_f);
this.tile(((this.bx + ((hxMod(l_i__2, 13) + 0.5) * this.q)) - (l_z__1 / 2)), ((this.by + ((hxInt((l_i__2 / 13)) + 0.5) * this.q)) - (l_z__1 / 2)), l_z__1, hxField(l_t, 'ch'), hxField(l_t, 'bl'), hxGet(kg_WordB.WC, hxMod(hxField(l_t, 'who'), 4)));
this.p.restore();
if (((hxField(l_t, 'last') == true) && (hxField(l_t, 'at') <= 0))) { this.a.edge(((this.bx + (hxMod(l_i__2, 13) * this.q)) + 1), ((this.by + (hxInt((l_i__2 / 13)) * this.q)) + 1), (this.q - 2.5), (this.q - 2.5), (this.q * 0.16), (-1543109), 1.6); } } } } } } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = this.pend;
while ((l_g__6 < l_g__7.length)) { dynamic l_x__2 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
this.tile((this.bx + (hxField(l_x__2, 'c') * this.q)), (this.by + (hxField(l_x__2, 'r') * this.q)), (this.q - 1.5), hxField(l_x__2, 'ch'), hxField(l_x__2, 'bl'), (-535957)); } }
dynamic l_x0 = ((l_wide == true) ? (l_w - l_side) : 8.0);
dynamic l_y__1 = ((l_wide == true) ? l_tp : ((this.by + l_S) + 8));
dynamic l_ww = ((l_wide == true) ? (l_side - 8) : (l_w - 16));
dynamic l_j = ((this.pend.length > 0) ? this.judge(this.pend) : null);
dynamic l_line; if ((this.think != null)) { l_line = this.a.T('The computer is thinking…', null); } else { if (!(this.allIn == true)) { l_line = this.a.T('Waiting for your friend to join…', null); } else { if ((l_j != null)) { { 
l_line = ((hxField(l_j, 'ok') == true) ? hxAdd(hxAdd(HxStr.toUpperCase(HxArr.join(hxField(l_j, 'ws'), ' + ')), ' = '), hxField(l_j, 's')) : hxField(l_j, 'why')); } } else { l_line = ((this.msg != '') ? this.msg : ((this.turn == this.me) ? this.a.T('Your move.', null) : this.a.T('Waiting for your friend’s move…', null))); } } }
this.a.txt(l_line, (l_x0 + (((l_wide == true) ? l_ww : (l_ww - 40)) / 2)), (l_y__1 + 11), 15, (((l_j != null) && (hxField(l_j, 'ok') == true)) ? (-868018) : (-1)), true, 0, ((l_wide == true) ? l_ww : (l_ww - 44)));
(l_y__1 = (l_y__1 + 26));
(this.rw = kg_U.min((l_ww / 7), 56));
(this.rx = (l_x0 + ((l_ww - (this.rw * 7)) / 2)));
(this.ry = l_y__1);
if (!(this.covered == true)) { { dynamic l_g__8 = 0;
dynamic l_g__9 = hxGet(this.racks, this.me).length;
while ((l_g__8 < l_g__9)) { dynamic l_i__3 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
dynamic l_u = false;
{ dynamic l_g__10 = 0;
dynamic l_g__11 = this.pend;
while ((l_g__10 < l_g__11.length)) { dynamic l_x__3 = hxGet(l_g__11, l_g__10);
(l_g__10 = l_g__10 + 1);
if ((hxField(l_x__3, 'ri') == l_i__3)) { (l_u = true); } } }
if (((l_u == true) || (this.grab == l_i__3))) { continue; }
dynamic l_s = ((this.swap != null) && (HxArr.indexOf(this.swap, l_i__3, null) >= 0));
this.tile(((this.rx + (l_i__3 * this.rw)) + 2), (this.ry - (((this.selR == l_i__3) || (l_s == true)) ? 7 : 0)), (this.rw - 5), hxGet(hxGet(this.racks, this.me), l_i__3), (hxGet(hxGet(this.racks, this.me), l_i__3) == '?'), ((l_s == true) ? (-875634) : hxGet(kg_WordB.WC, hxMod(this.me, 4)))); } } }
if ((this.grab >= 0)) { this.tile((this.gx - (this.rw * 0.55)), (this.gy - (this.rw * 0.9)), (this.rw * 1.1), hxGet(hxGet(this.racks, this.me), this.grab), (hxGet(hxGet(this.racks, this.me), this.grab) == '?'), hxGet(kg_WordB.WC, hxMod(this.me, 4))); }
(l_y__1 = (l_y__1 + (this.rw + 8)));
dynamic l_v = ((l_ww - 6) / 2);
this.a.btn(hxAdd(hxAdd('✓ ', this.a.T('Play word', null)), (((l_j != null) && (hxField(l_j, 'ok') == true)) ? hxAdd(hxAdd(' (+', hxField(l_j, 's')), ')') : '')), l_x0, l_y__1, l_v, 44, this.submit, true, (((l_j != null) && (hxField(l_j, 'ok') == true)) && (this.can() == true)));
this.a.btn(hxAdd('↩️ ', this.a.T('Take back', null)), ((l_x0 + l_v) + 6), l_y__1, l_v, 44, () { (l_gthis.pend = <dynamic>[]);
(l_gthis.selR = (-1));
(l_gthis.swap = null);
l_gthis.a.sound('tap', null); }, false, ((this.pend.length > 0) || (this.swap != null)));
(l_y__1 = (l_y__1 + 50));
(l_v = ((l_ww - 12) / 3));
this.a.btn(hxAdd('🔀 ', this.a.T('Shuffle', null)), l_x0, l_y__1, l_v, 42, () { (l_gthis.pend = <dynamic>[]);
(l_gthis.selR = (-1));
(hxSet(l_gthis.racks, l_gthis.me, kg_U.shuffle(hxGet(l_gthis.racks, l_gthis.me))));
l_gthis.a.sound('shuffle', null); }, false, null);
this.a.btn(hxAdd(hxAdd(hxAdd(hxAdd('🔄 ', this.a.T('Swap', null)), ' ('), hxGet(this.sw, this.me)), ')'), ((l_x0 + l_v) + 6), l_y__1, l_v, 42, this.doSwap, (this.swap != null), null);
this.a.btn(hxAdd(hxAdd(hxAdd(hxAdd('💡 ', this.a.T('Hint', null)), ' ('), hxGet(this.hn, this.me)), ')'), ((l_x0 + (2 * l_v)) + 12), l_y__1, l_v, 42, this.hint, false, null);
if ((l_wide == true)) { this.a.txt(hxAdd('👜 ', this.bag.length), (l_x0 + (l_ww / 2)), (l_y__1 + 62), 15, (-1), true, null, null); } else { this.a.txt(hxAdd('👜 ', this.bag.length), (l_w - 26), ((this.by + l_S) + 19), 13, (-855638017), true, null, null); } }
  dynamic sq(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor(((l_x - this.bx) / this.q));
dynamic l_r = HxMath.floor(((l_y - this.by) / this.q));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= 13)) || (l_r >= 13))) { return (-1); } else { return ((l_r * 13) + l_c); } }
  dynamic put(dynamic l_ri, dynamic l_k) { dynamic l_gthis = this;
dynamic l_ch = hxGet(hxGet(this.racks, this.me), l_ri);
dynamic l_go; l_go = (dynamic l_l, dynamic l_bl) { HxArr.push(l_gthis.pend, <String, dynamic>{'r': hxInt((l_k / 13)), 'c': hxMod(l_k, 13), 'ch': l_l, 'bl': l_bl, 'ri': l_ri});
(l_gthis.selR = (-1));
(l_gthis.msg = '');
l_gthis.a.sound('card', null); };
if ((l_ch == '?')) { this.a.type(this.a.T('Which letter should the star tile be?', null), '', 1, (dynamic l_t) { (l_t = HxStr.toLowerCase(l_t));
if ((((l_t.length == 1) && (l_t.compareTo('a') >= 0)) && (l_t.compareTo('z') <= 0))) { l_go(l_t, true); } }, null); } else { l_go(l_ch, false); } }
  dynamic ox = 0.0;
  dynamic oy = 0.0;
  dynamic back0;
  dynamic down(dynamic l_x, dynamic l_y) { if (((this.mode == '') || (this.over == true))) { return null; }
(this.ox = l_x);
(this.oy = l_y);
(this.back0 = null);
if (((((l_y > (this.ry - 8)) && (l_y < ((this.ry + this.rw) + 4))) && (l_x > this.rx)) && (l_x < (this.rx + (this.rw * 7))))) { { dynamic l_i = hxInt(((l_x - this.rx) / this.rw));
if (((l_i >= hxGet(this.racks, this.me).length) || (this.covered == true))) { return null; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.pend;
while ((l_g < l_g__1.length)) { dynamic l_z = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxField(l_z, 'ri') == l_i)) { return null; } } }
if ((this.swap != null)) { { if (!(HxArr.remove(this.swap, l_i) == true)) { HxArr.push(this.swap, l_i); }
this.a.sound('tap', null);
return null; } }
(this.grab = l_i);
(this.gx = l_x);
(this.gy = l_y);
return null; } }
dynamic l_k = this.sq(l_x, l_y);
if ((l_k < 0)) { return null; }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.pend;
while ((l_g__2 < l_g__3.length)) { dynamic l_z__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((((hxField(l_z__1, 'r') * 13) + hxField(l_z__1, 'c')) == l_k)) { { HxArr.remove(this.pend, l_z__1);
(this.back0 = l_z__1);
(this.grab = hxField(l_z__1, 'ri'));
(this.gx = l_x);
(this.gy = l_y);
return null; } } } } }
  dynamic move(dynamic l_x, dynamic l_y) { if ((this.grab >= 0)) { { (this.gx = l_x);
(this.gy = l_y); } } }
  dynamic up(dynamic l_x, dynamic l_y) { if (((this.mode == '') || (this.over == true))) { return null; }
dynamic l_mv = (kg_U.hyp((l_x - this.ox), (l_y - this.oy)) > 12);
if ((this.grab >= 0)) { { dynamic l_g = this.grab;
(this.grab = (-1));
if ((l_mv == true)) { { dynamic l_k = this.sq(l_x, (l_y - (this.rw * 0.35)));
if (((((l_k >= 0) && (hxGet(this.b, l_k) == null)) && (this.taken(l_k) == null)) && (this.can() == true))) { { this.put(l_g, l_k);
return null; } }
if (((l_y > (this.ry - 20)) && (this.back0 == null))) { { dynamic l_i = kg_U.clampI(hxInt(((l_x - this.rx) / this.rw)), 0, (hxGet(this.racks, this.me).length - 1));
if ((l_i != l_g)) { { (this.pend = <dynamic>[]);
dynamic l_c = hxGet(HxArr.splice(hxGet(this.racks, this.me), l_g, 1), 0);
HxArr.insert(hxGet(this.racks, this.me), l_i, l_c);
this.a.sound('tap', null); } } } }
return null; } }
if ((this.back0 != null)) { { this.a.sound('tap', null);
return null; } }
(this.selR = ((this.selR == l_g) ? (-1) : l_g));
this.a.sound('tap', 0.5);
return null; } }
dynamic l_k__1 = this.sq(l_x, l_y);
if ((l_k__1 < 0)) { return null; }
if ((hxGet(this.b, l_k__1) != null)) { { dynamic l_r = hxInt((l_k__1 / 13));
dynamic l_c__1 = hxMod(l_k__1, 13);
dynamic l_o = <dynamic>[];
{ { dynamic l_d_0 = 0;
dynamic l_d_1 = 1;
dynamic l_y0 = l_r;
dynamic l_x1 = l_c__1;
dynamic l_w = '';
while (((((l_y0 - l_d_0) >= 0) && ((l_x1 - l_d_1) >= 0)) && (hxGet(this.b, ((((l_y0 - l_d_0) * 13) + l_x1) - l_d_1)) != null))) { (l_y0 = (l_y0 - l_d_0));
(l_x1 = (l_x1 - l_d_1)); }
while ((((l_y0 < 13) && (l_x1 < 13)) && (hxGet(this.b, ((l_y0 * 13) + l_x1)) != null))) { (l_w = hxAdd(l_w, hxField(hxGet(this.b, ((l_y0 * 13) + l_x1)), 'ch')));
(l_y0 = (l_y0 + l_d_0));
(l_x1 = (l_x1 + l_d_1)); }
if ((l_w.length > 1)) { HxArr.push(l_o, this.mean(l_w)); } }
{ dynamic l_d_0__1 = 1;
dynamic l_d_1__1 = 0;
dynamic l_y0__1 = l_r;
dynamic l_x1__1 = l_c__1;
dynamic l_w__1 = '';
while (((((l_y0__1 - l_d_0__1) >= 0) && ((l_x1__1 - l_d_1__1) >= 0)) && (hxGet(this.b, ((((l_y0__1 - l_d_0__1) * 13) + l_x1__1) - l_d_1__1)) != null))) { (l_y0__1 = (l_y0__1 - l_d_0__1));
(l_x1__1 = (l_x1__1 - l_d_1__1)); }
while ((((l_y0__1 < 13) && (l_x1__1 < 13)) && (hxGet(this.b, ((l_y0__1 * 13) + l_x1__1)) != null))) { (l_w__1 = hxAdd(l_w__1, hxField(hxGet(this.b, ((l_y0__1 * 13) + l_x1__1)), 'ch')));
(l_y0__1 = (l_y0__1 + l_d_0__1));
(l_x1__1 = (l_x1__1 + l_d_1__1)); }
if ((l_w__1.length > 1)) { HxArr.push(l_o, this.mean(l_w__1)); } } }
if ((l_o.length > 0)) { this.a.show('📖', this.a.T('What it means', null), HxArr.join(l_o, '\n\n'), <dynamic>[<String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': true}], this.a.shut, null); }
return null; } }
if ((((this.selR >= 0) && (this.taken(l_k__1) == null)) && (this.can() == true))) { this.put(this.selR, l_k__1); } }
  dynamic taken(dynamic l_k) { { dynamic l_g = 0;
dynamic l_g__1 = this.pend;
while ((l_g < l_g__1.length)) { dynamic l_z = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((((hxField(l_z, 'r') * 13) + hxField(l_z, 'c')) == l_k)) { return l_z; } } }
return null; }
  dynamic key(dynamic l_k) { if ((l_k == 'Enter')) { { this.submit();
return true; } }
if ((l_k == 'Backspace')) { { if ((this.pend.length > 0)) { HxArr.pop(this.pend); }
return true; } }
return false; }
  void nw_kg_WordB(dynamic l_a) { nw_kg_Game(l_a);
(this.net = (kg_Net()..nw_kg_Net(l_a))); }
}
class kg_Journey extends kg_Game {
  static dynamic WHO = <dynamic>['David', 'Ruth', 'Peter', 'Esther', 'Daniel', 'Joseph'];
  static dynamic RING = <dynamic>[(-13668416), (-12742834), (-3904984), (-8765515), (-5098193), (-15824246)];
  static dynamic LAD = <dynamic>[<dynamic>[4, 25, 0], <dynamic>[9, 31, 1], <dynamic>[21, 42, 2], <dynamic>[28, 56, 3], <dynamic>[36, 57, 4], <dynamic>[51, 72, 5], <dynamic>[63, 84, 6], <dynamic>[71, 91, 7]];
  static dynamic SER = <dynamic>[<dynamic>[17, 7, 0], <dynamic>[33, 12, 1], <dynamic>[48, 26, 2], <dynamic>[74, 53, 4], <dynamic>[87, 58, 5], <dynamic>[62, 19, 3], <dynamic>[93, 69, 6], <dynamic>[55, 35, 7], <dynamic>[44, 24, 8], <dynamic>[98, 78, 9]];
  static dynamic SCR = <dynamic>[14, 39, 46, 66, 79, 89];
  static dynamic WEL = <dynamic>[11, 60, 82];
  static dynamic GOOD = <dynamic>[<dynamic>['You shared your lunch with a hungry child.', 'Luke', 3, 11], <dynamic>['You prayed for your family before bed.', '1 Thessalonians', 5, 17], <dynamic>['You helped a traveller who had fallen, like the Good Samaritan.', 'Luke', 10, 37], <dynamic>['You forgave a friend who hurt you.', 'Ephesians', 4, 32], <dynamic>['You told the truth, even when it was hard.', 'Ephesians', 4, 25], <dynamic>['You helped your mother and father at home.', 'Exodus', 20, 12], <dynamic>['You visited someone who was sick.', 'Matthew', 25, 36], <dynamic>['You thanked God for everything.', '1 Thessalonians', 5, 18]];
  static dynamic BAD = <dynamic>[<dynamic>['You told a lie.', 'Proverbs', 12, 22], <dynamic>['You lost your temper and shouted.', 'James', 1, 20], <dynamic>['You wanted more and more things.', 'Luke', 12, 15], <dynamic>['You thought you were better than others.', 'Proverbs', 16, 18], <dynamic>['You were jealous of a friend.', '1 Corinthians', 13, 4], <dynamic>['You grumbled and complained.', 'Philippians', 2, 14], <dynamic>['You said unkind words.', 'Ephesians', 4, 29], <dynamic>['You disobeyed your parents.', 'Ephesians', 6, 1], <dynamic>['You laughed at someone.', 'Matthew', 7, 12], <dynamic>['You fell asleep instead of praying.', 'Matthew', 26, 41]];
  static dynamic cell(dynamic l_n) { dynamic l_r = hxInt(((l_n - 1) / 10));
dynamic l_c = hxMod((l_n - 1), 10);
if ((hxMod(l_r, 2) == 1)) { (l_c = (9 - l_c)); }
return <dynamic>[((l_c * 100) + 50), (((9 - l_r) * 100) + 50)]; }
  static dynamic snake(dynamic l_s) { dynamic l_z = hxGet(kg_Journey.SER, l_s);
dynamic l_A = kg_Journey.cell(hxGet(l_z, 0));
dynamic l_B = kg_Journey.cell(hxGet(l_z, 1));
dynamic l_x1 = hxGet(l_A, 0);
dynamic l_y1 = hxGet(l_A, 1);
dynamic l_dx = (hxGet(l_B, 0) - l_x1);
dynamic l_dy = ((hxGet(l_B, 1) + 18) - l_y1);
dynamic l_L = kg_U.hyp(l_dx, l_dy);
dynamic l_nx = ((-l_dy) / l_L);
dynamic l_ny = (l_dx / l_L);
dynamic l_wv = kg_U.max(1.5, (l_L / 190));
dynamic l_am = kg_U.min(46, (16 + (l_L / 14)));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 61)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_t = (l_i / 60);
dynamic l_w = ((HxMath.sin(((((l_t * 3.141592653589793) * l_wv) * 2) + ((hxMod(l_s, 2) == 1) ? 3.141592653589793 : 0))) * l_am) * HxMath.sin((kg_U.min(1, (l_t * 1.2)) * 3.141592653589793)));
HxArr.push(l_g, <dynamic>[((l_x1 + (l_dx * l_t)) + (l_nx * l_w)), (((l_y1 + (l_dy * l_t)) + (l_ny * l_w)) + 20)]); } }
return l_g; }
  dynamic pl = <dynamic>[];
  dynamic n = 0;
  dynamic chosen = <dynamic>[];
  dynamic choosing = false;
  dynamic turn = 0;
  dynamic busy = false;
  dynamic lv = 'easy';
  dynamic exact = false;
  dynamic nser = 5;
  dynamic die = 1;
  dynamic roll = 0.0;
  dynamic mv = null;
  dynamic qs;
  dynamic qi = 0;
  dynamic q;
  dynamic net;
  dynamic sess;
  dynamic st;
  dynamic applied = 0;
  dynamic gen = 1;
  dynamic lobby = false;
  dynamic ans = <dynamic>[];
  dynamic forced = null;
  dynamic auto = false;
  dynamic k = 1.0;
  dynamic bx = 0.0;
  dynamic by = 0.0;
  dynamic fast = false;
  dynamic live = false;
  dynamic start() { this.setup(); }
  dynamic setup() { dynamic l_gthis = this;
this.net.stop();
(this.lobby = false);
(this.live = false);
(this.choosing = false);
(this.over = true);
(this.pl = <dynamic>[]);
(this.sess = null);
(this.q = null);
(this.mv = null);
(this.busy = false);
(this.lv = this.a.level);
dynamic l_b = <dynamic>[<String, dynamic>{'t': hxAdd('💻 ', this.a.T('Against the computer', null)), 'f': () { l_gthis.pickFor(1); }, 'main': true}];
{ { dynamic l_m = 2;
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('{0} players', <dynamic>[2])), 'f': () { l_gthis.pickFor(l_m); }, 'main': false}); }
{ dynamic l_m__1 = 3;
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('{0} players', <dynamic>[3])), 'f': () { l_gthis.pickFor(l_m__1); }, 'main': false}); }
{ dynamic l_m__2 = 4;
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('👥 ', this.a.T('{0} players', <dynamic>[4])), 'f': () { l_gthis.pickFor(l_m__2); }, 'main': false}); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('🌐 ', this.a.T('Play with a friend online', null)), 'f': () { l_gthis.net.choose('journey', () { return <String, dynamic>{'lvl': l_gthis.lv, 'seed': kg_U.ri(1, 999999999), 'pl': <dynamic>[], 'go': 0, 'log': <dynamic>[], 'n': 1}; }, l_gthis.join, l_gthis.setup); }, 'main': false});
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false});
this.a.show('🏛️', this.a.T('Journey to Jerusalem', null), this.a.T('Walk the road from Galilee to the Temple in Jerusalem. Good deeds are ladders that lift you up; sins are serpents that pull you down. Roll the die and be the first to reach the Temple!', null), l_b, this.a.quit, null); }
  dynamic pickFor(dynamic l_c) { this.a.shut();
(this.n = l_c);
(this.chosen = <dynamic>[]);
(this.choosing = true); }
  dynamic cfg() { (this.exact = (this.lv == 'hard'));
(this.nser = ((this.lv == 'easy') ? 5 : ((this.lv == 'medium') ? 8 : 10))); }
  dynamic begin() { (this.choosing = false);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.chosen;
while ((l_g__1 < l_g__2.length)) { dynamic l_c = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'c': l_c, 'pos': 1, 'cpu': false, 'remote': false, 'x': 0.0, 'y': 0.0, 'hop': 0.0}); } }
(this.pl = l_g);
if ((this.n == 1)) { { dynamic l_g__3 = <dynamic>[];
{ if ((HxArr.indexOf(this.chosen, 0, null) < 0)) { HxArr.push(l_g__3, 0); }
if ((HxArr.indexOf(this.chosen, 1, null) < 0)) { HxArr.push(l_g__3, 1); }
if ((HxArr.indexOf(this.chosen, 2, null) < 0)) { HxArr.push(l_g__3, 2); }
if ((HxArr.indexOf(this.chosen, 3, null) < 0)) { HxArr.push(l_g__3, 3); }
if ((HxArr.indexOf(this.chosen, 4, null) < 0)) { HxArr.push(l_g__3, 4); }
if ((HxArr.indexOf(this.chosen, 5, null) < 0)) { HxArr.push(l_g__3, 5); } }
dynamic l_l = l_g__3;
HxArr.push(this.pl, <String, dynamic>{'c': kg_U.pick(l_l), 'pos': 1, 'cpu': true, 'remote': false, 'x': 0.0, 'y': 0.0, 'hop': 0.0}); } }
this.ready(); }
  dynamic ready() { this.cfg();
(this.turn = 0);
(this.busy = false);
(this.over = false);
(this.live = true);
(this.qs = kg_Bank.questions(this.a, this.lv, 'mixed'));
(this.qi = 0);
(this.q = null);
(this.mv = null);
this.placeAll();
this.a.sound('bell', 0.6);
if ((hxField(hxGet(this.pl, 0), 'cpu') == true)) { this.a.after(1, this.go); } }
  dynamic spot(dynamic l_i) { dynamic l_c = kg_Journey.cell(hxField(hxGet(this.pl, l_i), 'pos'));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.pl.length;
while ((l_g__1 < l_g__2)) { dynamic l_j = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if ((hxField(hxGet(this.pl, l_j), 'pos') == hxField(hxGet(this.pl, l_i), 'pos'))) { HxArr.push(l_g, l_j); } } }
dynamic l_m = l_g;
dynamic l_z = HxArr.indexOf(l_m, l_i, null);
return <dynamic>[(hxGet(l_c, 0) + ((l_z - ((l_m.length - 1) / 2)) * 30)), ((hxGet(l_c, 1) + 34) + (l_z * 4))]; }
  dynamic placeAll() { dynamic l_g = 0;
dynamic l_g__1 = this.pl.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_s = this.spot(l_i);
(hxPut(hxGet(this.pl, l_i), 'x', hxGet(l_s, 0)));
(hxPut(hxGet(this.pl, l_i), 'y', hxGet(l_s, 1))); } }
  dynamic walk(dynamic l_i, dynamic l_pts, dynamic l_d, dynamic l_hop, dynamic l_f) { (this.mv = <String, dynamic>{'i': l_i, 'pts': l_pts, 't': 0, 'd': ((this.fast == true) ? (l_d / 5) : l_d), 'hop': l_hop, 'f': l_f}); }
  dynamic idle(dynamic l_dt) { this.net.step(l_dt); }
  dynamic step(dynamic l_dt) { dynamic l_tmp = ((this.q != null) && (this.q.step(l_dt) == true));
if ((this.roll > 0)) { { (this.roll = (this.roll - l_dt));
if ((this.roll <= 0)) { { dynamic l_f = this.rolled;
(this.rolled = null);
if ((l_f != null)) { l_f(); } } }
return true; } }
if ((this.mv == null)) { { if (!(this.over == true)) { return this.live; } else { return false; } } }
dynamic l_m = this.mv;
dynamic l_o = hxInt(hxField(l_m, 't'));
(hxPut(l_m, 't', (hxField(l_m, 't') + ((l_dt / hxField(l_m, 'd')) * ((hxField(l_m, 'hop') == true) ? 1 : (hxField(l_m, 'pts').length - 1))))));
dynamic l_L = (hxField(l_m, 'pts').length - 1);
dynamic l_P = hxGet(this.pl, hxField(l_m, 'i'));
if ((hxField(l_m, 'hop') == true)) { { if (((hxInt(hxField(l_m, 't')) != l_o) && (l_o < l_L))) { this.a.sound('hop', null); } } }
if ((hxField(l_m, 't') >= l_L)) { { dynamic l_e = hxGet(hxField(l_m, 'pts'), l_L);
(hxPut(l_P, 'x', hxGet(l_e, 0)));
(hxPut(l_P, 'y', hxGet(l_e, 1)));
(hxPut(l_P, 'hop', 0));
(this.mv = null);
hxField(l_m, 'f')();
return true; } }
dynamic l_t;
if ((hxField(l_m, 'hop') == true)) { (l_t = hxField(l_m, 't')); } else { { dynamic l_u = (hxField(l_m, 't') / l_L);
(l_t = (((l_u < 0.5) ? ((2 * l_u) * l_u) : (1 - (HxMath.pow((((-2) * l_u) + 2), 2) / 2))) * l_L)); } }
dynamic l_i = kg_U.clampI(hxInt(l_t), 0, (l_L - 1));
dynamic l_z = (l_t - l_i);
dynamic l_A = hxGet(hxField(l_m, 'pts'), l_i);
dynamic l_B = hxGet(hxField(l_m, 'pts'), (l_i + 1));
(hxPut(l_P, 'x', (hxGet(l_A, 0) + ((hxGet(l_B, 0) - hxGet(l_A, 0)) * l_z))));
(hxPut(l_P, 'y', (hxGet(l_A, 1) + ((hxGet(l_B, 1) - hxGet(l_A, 1)) * l_z))));
(hxPut(l_P, 'hop', ((hxField(l_m, 'hop') == true) ? (HxMath.sin((l_z * 3.141592653589793)) * 38) : 0)));
return true; }
  dynamic rolled;
  dynamic go() { this.throwDie(0, null); }
  dynamic throwDie(dynamic l_fv, dynamic l_fa) { dynamic l_gthis = this;
if ((((this.busy == true) || !(this.live == true)) || (this.over == true))) { return null; }
(this.busy = true);
dynamic l_me = this.turn;
dynamic l_P = hxGet(this.pl, this.turn);
dynamic l_rep = (l_fv > 0);
dynamic l_v = ((l_rep == true) ? l_fv : kg_U.ri(1, 6));
(this.ans = <dynamic>[]);
(this.forced = l_fa);
(this.auto = ((hxField(l_P, 'cpu') == true) || (hxField(l_P, 'remote') == true)));
if (((this.sess != null) && !(l_rep == true))) { hxPost(this.applied, this.applied = this.applied + 1); }
this.a.sound('diceroll', null);
(this.roll = ((this.fast == true) ? 0.15 : 1));
(this.rolled = () { if ((l_P != hxGet(l_gthis.pl, l_me))) { return null; }
(l_gthis.die = l_v);
if (!(l_gthis.fast == true)) { l_gthis.a.say(hxAdd(hxAdd(hxAdd('🎲 ', l_gthis.name(l_me)), ': '), l_v), 1.6); }
dynamic l_done; l_done = () { if (((l_gthis.sess != null) && !(l_rep == true))) { { dynamic l_ev = <String, dynamic>{'p': l_me, 'v': l_v, 'a': HxArr.copy(l_gthis.ans)};
dynamic l_g = l_gthis.gen;
l_gthis.net.update(l_gthis.sess, (dynamic l_c) { if ((hxField(l_c, 'log') == null)) { (hxPut(l_c, 'log', <dynamic>[])); }
dynamic l_cn = ((hxField(l_c, 'n') == null) ? 1 : hxField(l_c, 'n'));
if ((l_cn == l_g)) { HxArr.push(hxField(l_c, 'log'), l_ev); }
return l_c; }, (dynamic l_p_) {  }, (dynamic l_w) { l_gthis.a.say(l_w, 5); }, null); } } };
dynamic l_on; l_on = () { l_gthis.advance(l_me, l_v, () { l_gthis.land((l_v == 6), l_done); }); };
if (((l_gthis.exact == true) && ((hxField(l_P, 'pos') + l_v) > 100))) { l_gthis.card('ℹ️', 'Too far!', l_gthis.a.T('You need exactly {0} to reach the Temple. You walk to the Temple steps and back.', <dynamic>[(100 - hxField(l_P, 'pos'))]), 'OK', l_on); } else { l_on(); } }); }
  dynamic advance(dynamic l_i, dynamic l_v, dynamic l_f) { dynamic l_gthis = this;
dynamic l_P = hxGet(this.pl, l_i);
dynamic l_pts = <dynamic>[<dynamic>[hxField(l_P, 'x'), hxField(l_P, 'y')]];
dynamic l_d = 1;
{ dynamic l_g = 0;
dynamic l_g__1 = l_v;
while ((l_g < l_g__1)) { dynamic l_s = hxPost(l_g, l_g = l_g + 1);
dynamic l_x = (hxField(l_P, 'pos') + l_d);
if ((l_x > 100)) { { if ((this.exact == true)) { { (l_d = (-1));
(l_x = (hxField(l_P, 'pos') - 1)); } } else { (l_x = 100); } } }
if ((l_x == hxField(l_P, 'pos'))) { break; }
(hxPut(l_P, 'pos', l_x));
dynamic l_c = kg_Journey.cell(l_x);
HxArr.push(l_pts, <dynamic>[hxGet(l_c, 0), (hxGet(l_c, 1) + 34)]); } }
if ((l_pts.length < 2)) { { l_f();
return null; } }
this.walk(l_i, l_pts, 0.32, true, () { l_gthis.placeAll();
l_f(); }); }
  dynamic card(dynamic l_icon, dynamic l_t, dynamic l_x, dynamic l_b, dynamic l_f) { dynamic l_gthis = this;
dynamic l_gone = <dynamic>[false];
dynamic l_on; l_on = () { if ((hxGet(l_gone, 0) == true)) { return null; }
(hxSet(l_gone, 0, true));
l_gthis.a.shut();
l_f(); };
if ((this.fast == true)) { { l_f();
return null; } }
this.a.show(l_icon, this.a.T(l_t, null), l_x, <dynamic>[<String, dynamic>{'t': this.a.T(l_b, null), 'f': l_on, 'main': true}], null, null);
if ((this.auto == true)) { this.a.after(2.6, l_on); } }
  dynamic verse(dynamic l_l) { dynamic l_t = this.p.verse(hxGet(l_l, 1), hxGet(l_l, 2), hxGet(l_l, 3), hxGet(l_l, 3));
return hxAdd(this.a.T(hxGet(l_l, 0), null), (((l_t == null) || (l_t == '')) ? '' : hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd('\n\n“', l_t), '”\n'), this.a.T(hxGet(l_l, 1), null)), ' '), HxStd.string(hxGet(l_l, 2))), ':'), HxStd.string(hxGet(l_l, 3))))); }
  dynamic land(dynamic l_six, dynamic l_done) { dynamic l_gthis = this;
dynamic l_i = this.turn;
dynamic l_P = hxGet(this.pl, l_i);
if ((hxField(l_P, 'pos') >= 100)) { { l_done();
this.win(l_i);
return null; } }
dynamic l_rest; l_rest = () { if ((l_six == true)) { l_gthis.card('🎲', 'You rolled a 6!', l_gthis.a.T('Roll again.', null), 'Roll again', () { l_done();
l_gthis.again(); }); } else { { l_done();
l_gthis.next(); } } };
{ dynamic l_g = 0;
dynamic l_g__1 = kg_Journey.LAD;
while ((l_g < l_g__1.length)) { dynamic l_l = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxGet(l_l, 0) == hxField(l_P, 'pos'))) { { this.a.sound('good', null);
this.card('🪜', 'A good deed!', this.verse(hxGet(kg_Journey.GOOD, hxGet(l_l, 2))), 'Climb up!', () { l_gthis.a.sound('climb', null);
(hxPut(l_P, 'pos', hxGet(l_l, 1)));
dynamic l_A = kg_Journey.cell(hxGet(l_l, 0));
dynamic l_B = kg_Journey.cell(hxGet(l_l, 1));
l_gthis.walk(l_i, <dynamic>[<dynamic>[hxGet(l_A, 0), (hxGet(l_A, 1) + 30)], <dynamic>[hxGet(l_B, 0), (hxGet(l_B, 1) + 30)]], 1.3, false, () { l_gthis.placeAll();
l_rest(); }); });
return null; } } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.nser;
while ((l_g__2 < l_g__3)) { dynamic l_s = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((hxGet(hxGet(kg_Journey.SER, l_s), 0) == hxField(l_P, 'pos'))) { { this.a.sound('hiss', null);
this.card('🐍', 'Oh no, a serpent!', this.verse(hxGet(kg_Journey.BAD, hxGet(hxGet(kg_Journey.SER, l_s), 2))), 'Slide down', () { l_gthis.a.sound('slither', null);
(hxPut(l_P, 'pos', hxGet(hxGet(kg_Journey.SER, l_s), 1)));
l_gthis.walk(l_i, kg_Journey.snake(l_s), 1.8, false, () { l_gthis.placeAll();
l_gthis.card('🙏', 'Say sorry to God, and keep going. He forgives!', l_gthis.verse(<dynamic>['', '1 John', 1, 9]), 'Amen →', l_rest); }); });
return null; } } } }
if ((HxArr.indexOf(kg_Journey.SCR, hxField(l_P, 'pos'), null) >= 0)) { { dynamic l_x = hxGet(this.qs, hxMod(hxPost(this.qi, this.qi = this.qi + 1), this.qs.length));
this.a.sound('letter', null);
dynamic l_after; l_after = (dynamic l_ok) { HxArr.push(l_gthis.ans, ((l_ok == true) ? 1 : 0));
(l_gthis.q = null);
if ((l_ok == true)) { l_gthis.advance(l_i, 3, () { if ((hxField(l_P, 'pos') >= 100)) { { l_done();
l_gthis.win(l_i); } } else { l_gthis.land(l_six, l_done); } }); } else { l_rest(); } };
if (((this.fast == true) && (this.forced != null))) { { l_after(((this.forced.length > 0) && (HxArr.shift(this.forced) == 1)));
return null; } }
(this.q = (kg_Ask()..nw_kg_Ask(this.a, hxField(l_x, 'q'), hxField(l_x, 'a'), 0, l_after)));
if ((this.auto == true)) { { (this.q.lock = true);
dynamic l_ok__1 = ((this.forced != null) ? ((this.forced.length > 0) && (HxArr.shift(this.forced) == 1)) : (kg_U.rnd() < ((this.lv == 'easy') ? 0.5 : ((this.lv == 'medium') ? 0.62 : 0.75))));
this.a.after(2, () { if ((l_gthis.q != null)) { { dynamic l_c = HxArr.indexOf(l_gthis.q.an, l_gthis.q.right, null);
l_gthis.q.choose(((l_ok__1 == true) ? l_c : hxMod((l_c + 1), l_gthis.q.an.length))); } } }); } }
return null; } }
if ((HxArr.indexOf(kg_Journey.WEL, hxField(l_P, 'pos'), null) >= 0)) { { this.a.sound('splash', null);
this.card('💧', 'A well of fresh water!', this.a.T('Drink and rest a moment, then roll again.', null), 'Roll again', () { l_done();
l_gthis.again(); });
return null; } }
l_rest(); }
  dynamic again() { (this.busy = false);
if ((hxField(hxGet(this.pl, this.turn), 'cpu') == true)) { this.a.after(0.7, this.go); }
this.pump(); }
  dynamic next() { (this.turn = hxMod((this.turn + 1), this.pl.length));
(this.busy = false);
this.placeAll();
if ((hxField(hxGet(this.pl, this.turn), 'cpu') == true)) { this.a.after(0.9, this.go); } else { if ((((this.sess != null) && !(hxField(hxGet(this.pl, this.turn), 'remote') == true)) && !(this.fast == true))) { this.a.sound('bell', null); } }
this.pump(); }
  dynamic name(dynamic l_i) { dynamic l_P = hxGet(this.pl, l_i);
return hxAdd(this.a.T(hxGet(kg_Journey.WHO, hxField(l_P, 'c')), null), ((hxField(l_P, 'cpu') == true) ? ' 💻' : (((this.sess != null) && !(hxField(l_P, 'remote') == true)) ? hxAdd(hxAdd(' (', this.a.T('You', null)), ')') : ''))); }
  dynamic win(dynamic l_i) { dynamic l_gthis = this;
(this.over = true);
(this.busy = true);
this.placeAll();
dynamic l_P = hxGet(this.pl, l_i);
dynamic l_hum = (!(hxField(l_P, 'cpu') == true) && !(hxField(l_P, 'remote') == true));
dynamic l_g = this.p.verse('Psalms', 122, 1, 1);
this.a.sound('fanfare', null);
if ((l_hum == true)) { this.a.award(); }
if (!(hxField(l_P, 'cpu') == true)) { this.a.confetti(); }
this.a.after(1.2, () { l_gthis.a.show('', hxAdd(hxAdd(l_gthis.a.T(hxGet(kg_Journey.WHO, hxField(l_P, 'c')), null), ' · '), l_gthis.a.T(((l_hum == true) ? 'Welcome to the Temple in Jerusalem!' : ((hxField(l_P, 'remote') == true) ? 'reached the Temple first. Well played!' : 'The computer reached the Temple first this time. Try again!')), null)), (((l_g == null) || (l_g == '')) ? '' : hxAdd(hxAdd('“', l_g), '”')), <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Play again', null), 'f': () { if ((l_gthis.sess != null)) { { l_gthis.a.shut();
l_gthis.net.update(l_gthis.sess, (dynamic l_c) { (hxPut(l_c, 'log', <dynamic>[]));
dynamic l_cn = ((hxField(l_c, 'n') == null) ? 1 : hxField(l_c, 'n'));
(hxPut(l_c, 'n', (l_cn + 1)));
(hxPut(l_c, 'seed', kg_U.ri(1, 999999999)));
return l_c; }, (dynamic l_d) { l_gthis.show(hxField(l_d, 'state')); }, (dynamic l_w) { l_gthis.a.say(l_w, null); }, null); } } else { l_gthis.setup(); } }, 'main': true}, <String, dynamic>{'t': hxAdd('🎮 ', l_gthis.a.T('All games', null)), 'f': l_gthis.a.quit, 'main': false}], l_gthis.a.shut, <String, dynamic>{'h': 110, 'd': (dynamic l_x, dynamic l_y, dynamic l_w__1) { l_gthis.man(hxField(l_P, 'c'), (l_x + (l_w__1 / 2)), (l_y + 108), 1.05); }}); }); }
  dynamic join(dynamic l_s, dynamic l_d) { dynamic l_gthis = this;
(this.sess = l_s);
this.net.watch(l_s, (dynamic l_x, dynamic l_same) { if ((l_x == null)) { { l_gthis.a.say(l_gthis.a.T('This online game has ended.', null), 5);
return null; } }
if (!(l_same == true)) { l_gthis.show(hxField(l_x, 'state')); } });
(this.st = null);
this.show(hxField(l_d, 'state'));
if ((hxField(l_s, 'seat') == 0)) { this.code(); } }
  dynamic code() { dynamic l_gthis = this;
this.a.show('🌐', kg_Net.two(hxField(this.sess, 'code')), this.a.T('Online: up to 4 players, each on their own phone.', null), <dynamic>[<String, dynamic>{'t': hxAdd('📤 ', this.a.T('Send the link', null)), 'f': () { l_gthis.net.share('journey', hxField(l_gthis.sess, 'code')); }, 'main': true}, <String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': false}], this.a.shut, null); }
  dynamic show(dynamic l_x) { (this.st = l_x);
dynamic l_nn = ((hxField(this.st, 'n') == null) ? 1 : hxField(this.st, 'n'));
if ((hxField(this.st, 'go') == 1)) { { if ((!(this.live == true) || (this.gen != l_nn))) { { (this.gen = l_nn);
(this.lobby = false);
(this.lv = hxField(this.st, 'lvl'));
dynamic l_l = hxField(this.st, 'pl');
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_z = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'c': hxField(l_z, 'c'), 'pos': 1, 'cpu': false, 'remote': (hxField(l_z, 's') != hxField(this.sess, 'seat')), 'x': 0.0, 'y': 0.0, 'hop': 0.0}); } }
(this.pl = l_g);
(this.applied = 0);
(this.a.card = null);
dynamic l_lg = ((hxField(this.st, 'log') == null) ? <dynamic>[] : hxField(this.st, 'log'));
(this.fast = (l_lg.length > 1));
this.ready(); } }
this.pump(); } } else { { (this.lobby = true);
(this.live = false);
(this.over = false); } }
this.a.touch(); }
  dynamic pump() { if ((((((this.sess == null) || (this.busy == true)) || !(this.live == true)) || (this.over == true)) || (this.st == null))) { { (this.fast = false);
return null; } }
dynamic l_lg = ((hxField(this.st, 'log') == null) ? <dynamic>[] : hxField(this.st, 'log'));
if ((this.applied >= l_lg.length)) { { (this.fast = false);
return null; } }
dynamic l_ev = hxGet(l_lg, this.applied);
(this.fast = ((l_lg.length - this.applied) > 1));
hxPost(this.applied, this.applied = this.applied + 1);
(this.turn = hxField(l_ev, 'p'));
dynamic l_A = ((hxField(l_ev, 'a') == null) ? <dynamic>[] : hxField(l_ev, 'a'));
this.throwDie(hxField(l_ev, 'v'), HxArr.copy(l_A)); }
  dynamic leave() { this.net.stop(); }
  dynamic menu() { if ((this.live == true)) { return HxArr.concat(<dynamic>[<String, dynamic>{'t': hxAdd('↩ ', this.a.T('Choose again', null)), 'f': this.setup}], ((this.sess != null) ? <dynamic>[<String, dynamic>{'t': hxAdd('🌐 ', kg_Net.two(hxField(this.sess, 'code'))), 'f': this.code}] : <dynamic>[])); } else { return <dynamic>[]; } }
  dynamic help() { return hxAdd(this.a.T('Roll the die and walk to the Temple. Ladders are good deeds, serpents pull you down, a scroll asks a question, and a well or a 6 lets you roll again.', null), ((this.exact == true) ? hxAdd(' ', this.a.T('The Temple must be reached exactly.', null)) : '')); }
  dynamic man(dynamic l_c, dynamic l_x, dynamic l_y, dynamic l_s) { this.p.img('pilgrims.png', (l_c * 208), 0, 208, 232, (l_x - (52 * l_s)), (l_y - (110 * l_s)), (104 * l_s), (116 * l_s)); }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.shade(0, 0, l_w, l_h, 0, (-8600337), (-2312844));
if (((this.choosing == true) || (this.lobby == true))) { { this.people(l_w, l_h);
return null; } }
if (!(this.live == true)) { return null; }
dynamic l_wide = (l_w > l_h);
dynamic l_side = ((l_wide == true) ? kg_U.max(190, (l_w * 0.28)) : 0.0);
dynamic l_tp = (this.a.top + ((l_wide == true) ? 6 : 52));
dynamic l_low = ((l_wide == true) ? 6.0 : 104.0);
(this.k = kg_U.min((((l_w - l_side) - 8) / 1000), ((((l_h - l_tp) - this.a.bottom) - l_low) / 1215)));
(this.bx = ((l_wide == true) ? (4 + ((((l_w - l_side) - 8) - (1000 * this.k)) / 2)) : ((l_w - (1000 * this.k)) / 2)));
(this.by = (l_tp + (((((l_h - l_tp) - this.a.bottom) - l_low) - (1215 * this.k)) / 2)));
this.a.box((this.bx - 4), (this.by - 4), ((1000 * this.k) + 8), ((1215 * this.k) + 8), 12, (-7710165));
this.p.img(hxAdd(hxAdd('journey-', this.lv), '.jpg'), 0, 0, 1000, 1215, this.bx, this.by, (1000 * this.k), (1215 * this.k));
this.p.save();
this.p.move(this.bx, (this.by + (215 * this.k)));
this.p.scale(this.k, this.k);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.pl.length;
while ((l_g__1 < l_g__2)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, l_i); } }
dynamic l_o = l_g;
HxArr.sort(l_o, (dynamic l_i__1, dynamic l_j) { if ((hxField(hxGet(l_gthis.pl, l_i__1), 'y') < hxField(hxGet(l_gthis.pl, l_j), 'y'))) { return (-1); } else { return 1; } });
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_o.length)) { dynamic l_i__2 = hxGet(l_o, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_P = hxGet(this.pl, l_i__2);
dynamic l_z = ((this.a.w < 520) ? 1.25 : 1.0);
this.p.begin();
this.p.arc(hxField(l_P, 'x'), hxField(l_P, 'y'), (27 * l_z), (11 * l_z), 0, 6.283185307179586);
this.p.fill(kg_U.al(hxGet(kg_Journey.RING, hxField(l_P, 'c')), 0.55), false);
if (((l_i__2 == this.turn) && !(this.over == true))) { this.p.stroke((-3462), 7); }
this.man(hxField(l_P, 'c'), hxField(l_P, 'x'), (hxField(l_P, 'y') - hxField(l_P, 'hop')), (0.95 * l_z)); } }
this.p.restore();
dynamic l_m = this.pl.length;
dynamic l_x0 = ((l_wide == true) ? ((l_w - l_side) + 4) : 8.0);
dynamic l_cw = ((l_wide == true) ? (l_side - 12) : ((l_w - 70) / l_m));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_m;
while ((l_g__4 < l_g__5)) { dynamic l_i__3 = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_x = ((l_wide == true) ? l_x0 : ((this.a.rtl == true) ? ((l_w - 8) - ((l_i__3 + 1) * l_cw)) : (8 + (l_i__3 * l_cw))));
dynamic l_y = ((l_wide == true) ? ((this.a.top + 54) + (l_i__3 * 50)) : (this.a.top + 8));
dynamic l_on = ((l_i__3 == this.turn) && !(this.over == true));
this.a.box(l_x, l_y, (l_cw - 5), 40, 12, ((l_on == true) ? (-3121) : (-1711276033)));
if ((l_on == true)) { this.a.edge(l_x, l_y, (l_cw - 5), 40, 12, (-868018), 2.5); }
this.a.disc((l_x + 13), (l_y + 20), 6, hxGet(kg_Journey.RING, hxField(hxGet(this.pl, l_i__3), 'c')));
this.a.txt(hxAdd(hxAdd(this.name(l_i__3), ' · '), hxField(hxGet(this.pl, l_i__3), 'pos')), ((l_x + (l_cw / 2)) + 5), (l_y + 20), 14, (-14016707), true, 0, (l_cw - 34)); } }
dynamic l_dz = 62.0;
dynamic l_mine = ((((!(this.busy == true) && !(this.over == true)) && !(hxField(hxGet(this.pl, this.turn), 'cpu') == true)) && !(hxField(hxGet(this.pl, this.turn), 'remote') == true)) && (this.q == null));
dynamic l_dx = ((l_wide == true) ? ((l_w - (l_side / 2)) - 31) : ((l_w / 2) - 31));
dynamic l_dy = ((l_wide == true) ? ((l_h - this.a.bottom) - 150) : (((l_h - this.a.bottom) - l_low) + 8));
dynamic l_v = ((this.roll > 0) ? (1 + hxInt((HxMath.random() * 6))) : this.die);
this.p.save();
this.p.move((l_dx + 31), (l_dy + 31));
if ((this.roll > 0)) { { this.p.turn((this.a.now * 14));
this.p.scale((1 + (HxMath.sin((this.roll * 9)) * 0.12)), (1 + (HxMath.sin((this.roll * 9)) * 0.12))); } } else { if ((l_mine == true)) { this.p.scale((1 + (HxMath.sin((this.a.now * 4)) * 0.05)), (1 + (HxMath.sin((this.a.now * 4)) * 0.05))); } }
if ((l_mine == true)) { this.a.box((-37), (-37), 74, 74, 18, (-1997356722)); }
this.a.box((-29), (-27), l_dz, l_dz, 14, 1426063360);
this.a.shade((-31), (-31), l_dz, l_dz, 14, (-1), (-1582142));
dynamic l_d; l_d = (dynamic l_i__4, dynamic l_j__1) { l_gthis.a.disc((l_i__4 * 17), (l_j__1 * 17), 6.2, (-5035987)); };
if ((hxMod(l_v, 2) == 1)) { l_d(0, 0); }
if ((l_v > 1)) { { l_d((-1), (-1));
l_d(1, 1); } }
if ((l_v > 3)) { { l_d(1, (-1));
l_d((-1), 1); } }
if ((l_v == 6)) { { l_d((-1), 0);
l_d(1, 0); } }
this.p.restore();
if ((l_mine == true)) { this.a.spot((l_dx - 50), (l_dy - 14), 162, 96, this.go); }
this.a.txt(((l_mine == true) ? this.a.T('Your turn: roll the die!', null) : ((this.over == true) ? '' : this.name(this.turn))), ((l_wide == true) ? (l_w - (l_side / 2)) : (l_w / 2)), (l_dy + 80), 15, (-14016707), true, 0, ((l_wide == true) ? (l_side - 12) : (l_w - 20)));
if ((this.q != null)) { { this.a.box(0, 0, l_w, l_h, 0, (-1727002592));
(this.a.spots = <dynamic>[]);
dynamic l_bw = kg_U.min((l_w - 24), 620);
this.a.txt(hxAdd('📜 ', this.a.T('A scroll with a question!', null)), (l_w / 2), (this.a.top + 36), 18, (-868018), true, 0, (l_w - 30));
this.q.draw(((l_w - l_bw) / 2), (this.a.top + 60), l_bw, (((l_h - this.a.top) - this.a.bottom) - 80)); } } }
  dynamic people(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
dynamic l_on = <dynamic>[];
dynamic l_mine = false;
if ((this.lobby == true)) { { dynamic l_g = 0;
dynamic l_g__1 = hxField(this.st, 'pl');
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
HxArr.push(l_on, hxField(l_x, 'c'));
if ((hxField(l_x, 's') == hxField(this.sess, 'seat'))) { (l_mine = true); } } } } else { (l_on = this.chosen); }
dynamic l_full = ((this.lobby == true) ? l_mine : (this.chosen.length >= this.n));
dynamic l_t; if ((this.lobby == true)) { { 
if ((l_mine == true)) { { 
if ((hxField(this.sess, 'seat') == 0)) { { 
l_t = ((l_on.length < 2) ? 'Waiting for your friends to join and choose a pilgrim…' : 'Everyone ready? Start when all your friends have chosen.'); } } else { l_t = 'Waiting for the first player to start the journey…'; } } } else { l_t = 'Choose your pilgrim:'; } } } else { l_t = 'Choose your pilgrim:'; }
this.a.txt(hxAdd((((!(this.lobby == true) && (this.n > 1)) && !(l_full == true)) ? hxAdd(hxAdd(hxAdd(this.a.T('Player', null), ' '), (this.chosen.length + 1)), ' · ') : ''), this.a.T(l_t, null)), (l_w / 2), (this.a.top + 74), 20, (-14016707), true, 0, (l_w - 30));
dynamic l_wide = (l_w > l_h);
dynamic l_cols = ((l_wide == true) ? 6 : 3);
dynamic l_cw = kg_U.min(((l_w - 20) / l_cols), 190);
dynamic l_chh = kg_U.min((l_cw * 1.5), ((((l_h - this.a.top) - this.a.bottom) - 190) / ((l_wide == true) ? 1 : 2)));
dynamic l_x0 = ((l_w - (l_cw * l_cols)) / 2);
dynamic l_y0 = (this.a.top + 100);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 6)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_x__1 = (l_x0 + (hxMod(l_i, l_cols) * l_cw));
dynamic l_y = (l_y0 + (hxInt((l_i / l_cols)) * l_chh));
dynamic l_z = HxArr.indexOf(l_on, l_i, null);
this.a.box((l_x__1 + 4), (l_y + 7), (l_cw - 8), (l_chh - 8), 16, 1140850688);
this.a.shade((l_x__1 + 4), (l_y + 4), (l_cw - 8), (l_chh - 8), 16, ((l_z >= 0) ? (-3920) : (-524)), ((l_z >= 0) ? (-868018) : (-990526)));
this.a.edge((l_x__1 + 4), (l_y + 4), (l_cw - 8), (l_chh - 8), 16, hxGet(kg_Journey.RING, l_i), ((l_z >= 0) ? 4 : 2));
this.man(l_i, (l_x__1 + (l_cw / 2)), ((l_y + l_chh) - 40), ((l_chh - 62) / 116));
this.a.txt(this.a.T(hxGet(kg_Journey.WHO, l_i), null), (l_x__1 + (l_cw / 2)), ((l_y + l_chh) - 20), 16, (-14016707), true, 0, (l_cw - 16));
if ((l_z >= 0)) { this.a.txt(hxAdd('', (l_z + 1)), (l_x__1 + 20), (l_y + 22), 17, hxGet(kg_Journey.RING, l_i), true, null, null); }
dynamic l_c = l_i;
if ((!(l_full == true) && (l_z < 0))) { this.a.spot(l_x__1, l_y, l_cw, l_chh, () { l_gthis.a.sound('tap', null);
if ((l_gthis.lobby == true)) { l_gthis.net.update(l_gthis.sess, (dynamic l_s) { if ((hxField(l_s, 'pl') == null)) { (hxPut(l_s, 'pl', <dynamic>[])); }
dynamic l_l = hxField(l_s, 'pl');
dynamic l_ok = (hxField(l_s, 'go') != 1);
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_l.length)) { dynamic l_e = hxGet(l_l, l_g__3);
(l_g__3 = l_g__3 + 1);
if (((hxField(l_e, 'c') == l_c) || (hxField(l_e, 's') == hxField(l_gthis.sess, 'seat')))) { (l_ok = false); } } }
if ((l_ok == true)) { HxArr.push(l_l, <String, dynamic>{'s': hxField(l_gthis.sess, 'seat'), 'c': l_c}); }
return l_s; }, (dynamic l_d) { l_gthis.show(hxField(l_d, 'state')); }, (dynamic l_e__1) { l_gthis.a.say(l_e__1, null); }, null); } else { { HxArr.push(l_gthis.chosen, l_c);
if ((l_gthis.chosen.length >= l_gthis.n)) { l_gthis.a.after(0.35, l_gthis.begin); } } } }); } } }
dynamic l_y__1 = ((l_h - this.a.bottom) - 66);
if (((this.lobby == true) && (hxField(this.sess, 'seat') == 0))) { { dynamic l_z__1 = kg_U.min(((l_w - 30) / 2), 260);
this.a.btn(hxAdd('▶ ', this.a.T('Start the journey', null)), (((l_w / 2) - l_z__1) - 4), l_y__1, l_z__1, 48, () { l_gthis.net.update(l_gthis.sess, (dynamic l_s__1) { if ((hxField(l_s__1, 'pl').length > 1)) { (hxPut(l_s__1, 'go', 1)); }
return l_s__1; }, (dynamic l_d__1) { l_gthis.show(hxField(l_d__1, 'state')); }, (dynamic l_e__2) { l_gthis.a.say(l_e__2, null); }, null); }, true, ((l_on.length > 1) && (l_mine == true)));
this.a.btn(hxAdd('🌐 ', kg_Net.two(hxField(this.sess, 'code'))), ((l_w / 2) + 4), l_y__1, l_z__1, 48, this.code, false, null); } } }
  dynamic key(dynamic l_k) { if (((((((l_k == 'Enter') && (this.live == true)) && !(this.busy == true)) && !(this.over == true)) && !(hxField(hxGet(this.pl, this.turn), 'cpu') == true)) && !(hxField(hxGet(this.pl, this.turn), 'remote') == true))) { { this.go();
return true; } }
return false; }
  void nw_kg_Journey(dynamic l_a) { nw_kg_Game(l_a);
(this.net = (kg_Net()..nw_kg_Net(l_a)));
(this.net.places = 4); }
}
class kg_Paul extends kg_Game {
  static dynamic W = 1600.0;
  static dynamic H = 1045.0;
  dynamic D;
  dynamic J;
  dynamic ji = 0;
  dynamic step0 = 0;
  dynamic cx = 800.0;
  dynamic cy = 520.0;
  dynamic z = 1.0;
  dynamic tx = 800.0;
  dynamic ty = 520.0;
  dynamic tz = 1.0;
  dynamic fly = false;
  dynamic wrong = 0;
  dynamic hints = 0;
  dynamic px = 0.0;
  dynamic py = 0.0;
  dynamic ship = false;
  dynamic go = null;
  dynamic path = <dynamic>[];
  dynamic panel = '';
  dynamic ref = '';
  dynamic fact = '';
  dynamic busy = true;
  dynamic fx = '';
  dynamic fxT = 0.0;
  dynamic drag = false;
  dynamic mvd = false;
  dynamic lx = 0.0;
  dynamic ly = 0.0;
  dynamic bad = '';
  dynamic badT = 0.0;
  dynamic ph = 120.0;
  dynamic open = true;
  dynamic start() { (this.D = this.a.json('paul'));
this.choose(); }
  dynamic choose() { dynamic l_gthis = this;
(this.busy = true);
(this.over = true);
(this.J = null);
(this.z = (this.tz = this.fit()));
(this.cx = (this.tx = 800));
(this.cy = (this.ty = 520));
dynamic l_b = <dynamic>[];
{ { dynamic l_k = 0;
dynamic l_j = hxGet(hxField(this.D, 'j'), 0);
dynamic l_tmp;
if ((this.p.get(hxAdd('paul.', 0)) == '1')) { (l_tmp = '✅ '); } else { { dynamic l_inlarr_0 = '1️⃣ ';
dynamic l_inlarr_1 = '2️⃣ ';
dynamic l_inlarr_2 = '3️⃣ ';
dynamic l_inlarr_3 = '4️⃣ ';
(l_tmp = l_inlarr_0); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(l_tmp, this.a.T(hxField(l_j, 'name'), null)), 'f': () { l_gthis.begin(l_k); }, 'main': true}); }
{ dynamic l_k__1 = 1;
dynamic l_j__1 = hxGet(hxField(this.D, 'j'), 1);
dynamic l_tmp__1;
if ((this.p.get(hxAdd('paul.', 1)) == '1')) { (l_tmp__1 = '✅ '); } else { { dynamic l_inlarr_0__1 = '1️⃣ ';
dynamic l_inlarr_1__1 = '2️⃣ ';
dynamic l_inlarr_2__1 = '3️⃣ ';
dynamic l_inlarr_3__1 = '4️⃣ ';
(l_tmp__1 = l_inlarr_1__1); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(l_tmp__1, this.a.T(hxField(l_j__1, 'name'), null)), 'f': () { l_gthis.begin(l_k__1); }, 'main': false}); }
{ dynamic l_k__2 = 2;
dynamic l_j__2 = hxGet(hxField(this.D, 'j'), 2);
dynamic l_tmp__2;
if ((this.p.get(hxAdd('paul.', 2)) == '1')) { (l_tmp__2 = '✅ '); } else { { dynamic l_inlarr_0__2 = '1️⃣ ';
dynamic l_inlarr_1__2 = '2️⃣ ';
dynamic l_inlarr_2__2 = '3️⃣ ';
dynamic l_inlarr_3__2 = '4️⃣ ';
(l_tmp__2 = l_inlarr_2__2); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(l_tmp__2, this.a.T(hxField(l_j__2, 'name'), null)), 'f': () { l_gthis.begin(l_k__2); }, 'main': false}); }
{ dynamic l_k__3 = 3;
dynamic l_j__3 = hxGet(hxField(this.D, 'j'), 3);
dynamic l_tmp__3;
if ((this.p.get(hxAdd('paul.', 3)) == '1')) { (l_tmp__3 = '✅ '); } else { { dynamic l_inlarr_0__3 = '1️⃣ ';
dynamic l_inlarr_1__3 = '2️⃣ ';
dynamic l_inlarr_2__3 = '3️⃣ ';
dynamic l_inlarr_3__3 = '4️⃣ ';
(l_tmp__3 = l_inlarr_3__3); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd(l_tmp__3, this.a.T(hxField(l_j__3, 'name'), null)), 'f': () { l_gthis.begin(l_k__3); }, 'main': false}); } }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('🎮 ', this.a.T('All games', null)), 'f': this.a.quit, 'main': false});
this.a.show('🗺️', this.a.T('Paul’s Journeys', null), this.a.T('Read the verses from Acts and follow Saint Paul across the Great Sea', null), l_b, this.a.quit, null); }
  dynamic fit() { return kg_U.max((this.a.w / 1600.0), (this.a.h / 1045.0)); }
  dynamic begin(dynamic l_k) { dynamic l_gthis = this;
(this.ji = l_k);
(this.J = hxGet(hxField(this.D, 'j'), l_k));
(this.step0 = 0);
(this.wrong = 0);
(this.hints = 0);
(this.path = <dynamic>[]);
dynamic l_c = this.city(0);
(this.px = hxGet(l_c, 0));
(this.py = hxGet(l_c, 1));
(this.ship = false);
HxArr.push(this.path, <dynamic>[this.px, this.py, 0, 0, 0]);
(this.over = false);
this.a.show('📖', hxAdd(hxAdd(this.a.T(hxField(this.J, 'name'), null), ' · '), this.a.ref(hxField(this.J, 'ref'))), this.a.T(hxField(this.J, 'intro'), null), <dynamic>[<String, dynamic>{'t': hxAdd('▶ ', this.a.T('Start', null)), 'f': () { l_gthis.a.shut();
l_gthis.tell(); }, 'main': true}], null, null);
this.look(l_k); }
  dynamic look(dynamic l_p_) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.J, 'stops');
while ((l_g__1 < l_g__2.length)) { dynamic l_s = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, this.pos(hxGet(l_s, 0))); } }
this.frame(l_g, 120); }
  dynamic pos(dynamic l_n) { return HxReflect.field(hxField(this.D, 'c'), l_n); }
  dynamic city(dynamic l_i) { return this.pos(hxGet(hxGet(hxField(this.J, 'stops'), l_i), 0)); }
  dynamic stops() { return hxField(this.J, 'stops').length; }
  dynamic frame(dynamic l_l, dynamic l_pad) { dynamic l_x0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y0 = 1e9;
dynamic l_y1 = -1e9;
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
(l_x0 = kg_U.min(l_x0, hxGet(l_q, 0)));
(l_x1 = kg_U.max(l_x1, hxGet(l_q, 0)));
(l_y0 = kg_U.min(l_y0, hxGet(l_q, 1)));
(l_y1 = kg_U.max(l_y1, hxGet(l_q, 1))); } }
dynamic l_hh = (this.a.h - this.ph);
(this.tz = kg_U.min((this.a.w / ((l_x1 - l_x0) + (l_pad * 2))), (l_hh / ((l_y1 - l_y0) + (l_pad * 2)))));
(this.tz = kg_U.clamp(this.tz, this.fit(), 3.2));
(this.tx = ((l_x0 + l_x1) / 2));
(this.ty = (((l_y0 + l_y1) / 2) - ((this.ph / 2) / this.tz)));
(this.fly = true); }
  dynamic verse(dynamic l_i) { dynamic l_v = hxGet(hxGet(hxField(this.J, 'stops'), l_i), 2);
dynamic l_t = this.p.verse(hxGet(l_v, 0), hxGet(l_v, 1), hxGet(l_v, 2), hxGet(l_v, 3));
if (((l_t == null) || (l_t == ''))) { (l_t = hxGet(l_v, 4)); }
return hxAdd(hxAdd('“', l_t), '”'); }
  dynamic vref(dynamic l_i) { dynamic l_v = hxGet(hxGet(hxField(this.J, 'stops'), l_i), 2);
return hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T(hxGet(l_v, 0), null), ' '), HxStd.string(hxGet(l_v, 1))), ':'), HxStd.string(hxGet(l_v, 2))), ((hxGet(l_v, 3) != hxGet(l_v, 2)) ? hxAdd('–', HxStd.string(hxGet(l_v, 3))) : '')); }
  dynamic tell() { dynamic l_s = hxGet(hxField(this.J, 'stops'), this.step0);
(this.fact = hxAdd(hxAdd(hxAdd(hxAdd(hxGet(l_s, 4), ' '), this.a.T(hxGet(l_s, 0), null)), ': '), this.a.T(hxGet(l_s, 3), null)));
if (((this.step0 + 1) >= this.stops())) { { this.end();
return null; } }
(this.panel = this.verse((this.step0 + 1)));
(this.ref = this.vref((this.step0 + 1)));
(this.busy = false);
if ((this.a.level == 'easy')) { this.frame(<dynamic>[this.city(this.step0), this.city((this.step0 + 1))], 190); } else { this.frame(<dynamic>[this.city(this.step0), <dynamic>[(this.px + 130), (this.py + 90)], <dynamic>[(this.px - 130), (this.py - 90)]], 120); }
this.a.sound('letter', 0.6);
this.a.touch(); }
  dynamic end() { dynamic l_gthis = this;
(this.busy = true);
(this.panel = '');
dynamic l_ok = (this.wrong <= hxInt((this.stops() * 0.7)));
this.p.set(hxAdd('paul.', this.ji), '1');
this.look(0);
this.a.after(1.6, () { l_gthis.a.won(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(l_gthis.a.T(hxField(l_gthis.J, 'name'), null), ' ✓'), '\n❌ '), l_gthis.wrong), ' · 💡 '), l_gthis.hints), '\n'), l_gthis.fact), null, null); }); }
  dynamic tap(dynamic l_n) { dynamic l_gthis = this;
if (((this.busy == true) || (this.J == null))) { return null; }
dynamic l_want = hxGet(hxGet(hxField(this.J, 'stops'), (this.step0 + 1)), 0);
if ((l_n != l_want)) { { hxPost(this.wrong, this.wrong = this.wrong + 1);
(this.bad = l_n);
(this.badT = 1);
this.a.sound('miss', null);
this.a.say(hxAdd(hxAdd(hxAdd(((this.a.level == 'hard') ? '' : hxAdd(this.a.T(l_n, null), '? ')), this.a.T('Not here.', null)), ' '), this.dir()), 3);
return null; } }
(this.busy = true);
this.a.sound('good', null);
(this.panel = '');
dynamic l_sea = (hxGet(hxGet(hxField(this.J, 'stops'), (this.step0 + 1)), 1) == 'sea');
dynamic l_A = this.city(this.step0);
dynamic l_B = this.city((this.step0 + 1));
dynamic l_dx = (hxGet(l_B, 0) - hxGet(l_A, 0));
dynamic l_dy = (hxGet(l_B, 1) - hxGet(l_A, 1));
dynamic l_L = kg_U.hyp(l_dx, l_dy);
dynamic l_k = ((l_sea == true) ? 0.2 : 0.08);
dynamic l_cxx = (((hxGet(l_A, 0) + hxGet(l_B, 0)) / 2) + (l_dy * l_k));
dynamic l_cyy = (((hxGet(l_A, 1) + hxGet(l_B, 1)) / 2) + ((l_sea == true) ? (HxMath.abs(l_dx) * l_k) : ((-HxMath.abs(l_dx)) * l_k)));
(this.ship = l_sea);
if ((l_sea == true)) { this.a.sound('splash', null); }
this.frame(<dynamic>[l_A, l_B, <dynamic>[l_cxx, l_cyy]], 130);
dynamic l_storm = (l_want == 'Malta');
if ((l_storm == true)) { { (this.fx = 'storm');
(this.fxT = 99); } }
(this.go = <String, dynamic>{'a': l_A, 'c': <dynamic>[l_cxx, l_cyy], 'b': l_B, 't': 0, 'f': () { HxArr.push(l_gthis.path, <dynamic>[hxGet(l_B, 0), hxGet(l_B, 1), l_cxx, l_cyy, ((l_sea == true) ? 1 : 0)]);
hxPost(l_gthis.step0, l_gthis.step0 = l_gthis.step0 + 1);
(l_gthis.ship = false);
dynamic l_e = hxGet(hxGet(hxField(l_gthis.J, 'stops'), l_gthis.step0), 5);
(l_gthis.fx = (((l_e == null) || (l_storm == true)) ? '' : l_e));
(l_gthis.fxT = ((l_gthis.fx == '') ? 0 : 2.2));
if ((l_gthis.fx == 'quake')) { l_gthis.a.sound('thunder', null); } else { if ((l_gthis.fx != '')) { l_gthis.a.sound('bell', null); } }
l_gthis.p.still();
if ((l_storm == true)) { { dynamic l_v = l_gthis.p.verse('Acts', 27, 24, 24);
l_gthis.a.show('⛈️', l_gthis.a.T('The storm', null), (((l_v == null) || (l_v == '')) ? '' : hxAdd(hxAdd('“', l_v), '”')), <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Keep going', null), 'f': () { l_gthis.a.shut();
l_gthis.tell(); }, 'main': true}], null, null); } } else { l_gthis.a.after(0.5, l_gthis.tell); } }}); }
  dynamic dir() { dynamic l_A = this.city(this.step0);
dynamic l_B = this.city((this.step0 + 1));
dynamic l_dx = (hxGet(l_B, 0) - hxGet(l_A, 0));
dynamic l_dy = (hxGet(l_B, 1) - hxGet(l_A, 1));
dynamic l_an = HxMath.atan2((-l_dy), l_dx);
dynamic l_i = hxMod((HxMath.round((l_an / 0.785398163397448279)) + 8), 8);
return hxGet(<dynamic>['➡️', '↗️', '⬆️', '↖️', '⬅️', '↙️', '⬇️', '↘️'], l_i); }
  dynamic hint() { if (((this.busy == true) || (this.J == null))) { return null; }
hxPost(this.hints, this.hints = this.hints + 1);
if ((hxMod(this.hints, 2) == 1)) { this.a.say(hxAdd(hxAdd(hxAdd('💡 ', this.a.T('From here, look this way:', null)), ' '), this.dir()), 4); } else { { dynamic l_B = this.city((this.step0 + 1));
this.frame(<dynamic>[l_B, <dynamic>[(hxGet(l_B, 0) + 60), (hxGet(l_B, 1) + 60)], <dynamic>[(hxGet(l_B, 0) - 60), (hxGet(l_B, 1) - 60)]], 60);
(this.bad = hxGet(hxGet(hxField(this.J, 'stops'), (this.step0 + 1)), 0));
(this.badT = (-3)); } }
this.a.sound('good', 0.5); }
  dynamic menu() { return <dynamic>[<String, dynamic>{'t': hxAdd('🗺️ ', this.a.T('Choose a journey:', null)), 'f': this.choose}]; }
  dynamic help() { return this.a.T('Read the verse: it names the next place. Find it on the map and tap it. Two fingers or the + and − buttons make the map larger.', null); }
  dynamic step(dynamic l_dt) { if ((this.fly == true)) { { dynamic l_k = (1 - HxMath.exp((-4.5 * l_dt)));
(this.cx = (this.cx + ((this.tx - this.cx) * l_k)));
(this.cy = (this.cy + ((this.ty - this.cy) * l_k)));
(this.z = (this.z * HxMath.pow((this.tz / this.z), l_k)));
if (((HxMath.abs((this.tz - this.z)) < 0.004) && (kg_U.hyp((this.tx - this.cx), (this.ty - this.cy)) < 0.5))) { (this.fly = false); } } }
this.keep();
if ((this.fxT > 0)) { (this.fxT = (this.fxT - l_dt)); }
if ((this.badT > 0)) { (this.badT = kg_U.max(0, (this.badT - l_dt))); }
if ((this.badT < 0)) { (this.badT = kg_U.min(0, (this.badT + l_dt))); }
if ((this.go != null)) { { (hxPut(this.go, 't', (hxField(this.go, 't') + (l_dt / kg_U.clamp((kg_U.hyp((hxGet(hxField(this.go, 'b'), 0) - hxGet(hxField(this.go, 'a'), 0)), (hxGet(hxField(this.go, 'b'), 1) - hxGet(hxField(this.go, 'a'), 1))) / 190), 1.3, 3.6)))));
if ((this.ship == true)) { { this.a.loop('sea', 0.8);
if ((this.fx == 'storm')) { { this.a.loop('wind', 1);
this.a.loop('rain', 0.8); } } } }
if ((hxField(this.go, 't') >= 1)) { { dynamic l_g = this.go;
(this.go = null);
(this.px = hxGet(hxField(l_g, 'b'), 0));
(this.py = hxGet(hxField(l_g, 'b'), 1));
this.a.loop('sea', 0);
this.a.loop('wind', 0);
this.a.loop('rain', 0);
hxField(l_g, 'f')(); } } else { { dynamic l_t = hxField(this.go, 't');
dynamic l_e = ((l_t * l_t) * (3 - (2 * l_t)));
dynamic l_u = (1 - l_e);
(this.px = ((((l_u * l_u) * hxGet(hxField(this.go, 'a'), 0)) + (((2 * l_u) * l_e) * hxGet(hxField(this.go, 'c'), 0))) + ((l_e * l_e) * hxGet(hxField(this.go, 'b'), 0))));
(this.py = ((((l_u * l_u) * hxGet(hxField(this.go, 'a'), 1)) + (((2 * l_u) * l_e) * hxGet(hxField(this.go, 'c'), 1))) + ((l_e * l_e) * hxGet(hxField(this.go, 'b'), 1)))); } } } }
return true; }
  dynamic keep() { (this.z = kg_U.clamp(this.z, this.fit(), 4));
(this.cx = kg_U.clamp(this.cx, ((this.a.w / 2) / this.z), (1600.0 - ((this.a.w / 2) / this.z))));
(this.cy = kg_U.clamp(this.cy, (((this.a.h / 2) - this.ph) / this.z), (1045.0 - (((this.a.h / 2) - this.a.bottom) / this.z)))); }
  dynamic leave() { this.p.still(); }
  dynamic wheelZoom(dynamic l_x, dynamic l_y) { return true; }
  dynamic draw(dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
this.a.box(0, 0, l_w, l_h, 0, (-10836526));
dynamic l_iw = (this.p.imgW('paul-map.jpg') / 1600.0);
dynamic l_x0 = (this.cx - ((l_w / 2) / this.z));
dynamic l_y0 = (this.cy - ((l_h / 2) / this.z));
dynamic l_sx = kg_U.max(0, l_x0);
dynamic l_sy = kg_U.max(0, l_y0);
dynamic l_ex = kg_U.min(1600.0, (l_x0 + (l_w / this.z)));
dynamic l_ey = kg_U.min(1045.0, (l_y0 + (l_h / this.z)));
this.p.img('paul-map.jpg', (l_sx * l_iw), (l_sy * l_iw), ((l_ex - l_sx) * l_iw), ((l_ey - l_sy) * l_iw), ((l_sx - l_x0) * this.z), ((l_sy - l_y0) * this.z), ((l_ex - l_sx) * this.z), ((l_ey - l_sy) * this.z));
dynamic l_X; l_X = (dynamic l_x) { return (((l_x - l_gthis.cx) * l_gthis.z) + (l_w / 2)); };
dynamic l_Y; l_Y = (dynamic l_y) { return (((l_y - l_gthis.cy) * l_gthis.z) + (l_h / 2)); };
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.D, 'r');
while ((l_g < l_g__1.length)) { dynamic l_r = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
this.a.txt(HxStr.toUpperCase(this.a.T(hxGet(l_r, 0), null)), l_X(hxGet(l_r, 1)), l_Y(hxGet(l_r, 2)), kg_U.clamp((20 * this.z), 9, 26), 2004507178, true, null, null); } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.D, 's');
while ((l_g__2 < l_g__3.length)) { dynamic l_r__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
this.a.txt(this.a.T(hxGet(l_r__1, 0), null), l_X(hxGet(l_r__1, 1)), l_Y(hxGet(l_r__1, 2)), kg_U.clamp((hxGet(l_r__1, 3) * this.z), 11, 40), (-1725273450), true, null, null); } }
dynamic l_leg; l_leg = (dynamic l_q, dynamic l_o, dynamic l_e) { l_gthis.p.begin();
dynamic l_n = hxInt(kg_U.max(6, ((kg_U.hyp((hxGet(l_q, 0) - hxGet(l_o, 0)), (hxGet(l_q, 1) - hxGet(l_o, 1))) * l_gthis.z) / 9)));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = (l_n + 1);
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_t = ((l_e * l_i) / l_n);
dynamic l_u = (1 - l_t);
dynamic l_x__1 = l_X(((((l_u * l_u) * hxGet(l_o, 0)) + (((2 * l_u) * l_t) * hxGet(l_q, 2))) + ((l_t * l_t) * hxGet(l_q, 0))));
dynamic l_y__1 = l_Y(((((l_u * l_u) * hxGet(l_o, 1)) + (((2 * l_u) * l_t) * hxGet(l_q, 3))) + ((l_t * l_t) * hxGet(l_q, 1))));
if ((hxMod(l_i, 2) == 0)) { l_gthis.p.to(l_x__1, l_y__1); } else { l_gthis.p.line(l_x__1, l_y__1); } } }
l_gthis.p.stroke((-855638017), 7);
l_gthis.p.stroke(((hxGet(l_q, 4) == 1) ? (-14721112) : (-5035987)), 4); };
{ dynamic l_g__6 = 1;
dynamic l_g__7 = this.path.length;
while ((l_g__6 < l_g__7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
l_leg(hxGet(this.path, l_i__1), hxGet(this.path, (l_i__1 - 1)), 1); } }
if ((this.go != null)) { l_leg(<dynamic>[hxGet(hxField(this.go, 'b'), 0), hxGet(hxField(this.go, 'b'), 1), hxGet(hxField(this.go, 'c'), 0), hxGet(hxField(this.go, 'c'), 1), ((this.ship == true) ? 1 : 0)], hxField(this.go, 'a'), ((hxField(this.go, 't') * hxField(this.go, 't')) * (3 - (2 * hxField(this.go, 't'))))); }
dynamic l_big = ((this.J != null) ? kg_U.clamp((this.z * 0.55), 0.8, 1.25) : 0.8);
{ dynamic l_g__8 = 0;
dynamic l_g__9 = HxReflect.fields(hxField(this.D, 'c'));
while ((l_g__8 < l_g__9.length)) { dynamic l_n__1 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
dynamic l_c = this.pos(l_n__1);
dynamic l_x__2 = l_X(hxGet(l_c, 0));
dynamic l_y__2 = l_Y(hxGet(l_c, 1));
if (((((l_x__2 < (-60)) || (l_y__2 < (-40))) || (l_x__2 > (l_w + 60))) || (l_y__2 > (l_h + 40)))) { continue; }
dynamic l_was = false;
if ((this.J != null)) { { dynamic l_g__10 = 0;
dynamic l_g__11 = (this.step0 + 1);
while ((l_g__10 < l_g__11)) { dynamic l_i__2 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
if ((hxGet(hxGet(hxField(this.J, 'stops'), l_i__2), 0) == l_n__1)) { (l_was = true); } } } }
dynamic l_g__12 = (((((this.a.level == 'easy') && !(this.busy == true)) && (this.J != null)) && (hxGet(hxGet(hxField(this.J, 'stops'), (this.step0 + 1)), 0) == l_n__1)) || ((this.bad == l_n__1) && (this.badT < 0)));
if ((l_g__12 == true)) { this.a.ring(l_x__2, l_y__2, (15 + (HxMath.sin((this.a.now * 5)) * 3)), (-11713), 4); }
this.a.disc(l_x__2, l_y__2, (9 * l_big), (-1));
this.a.disc(l_x__2, l_y__2, (6.5 * l_big), ((l_was == true) ? (-875234) : (((this.bad == l_n__1) && (this.badT > 0)) ? (-4179669) : (-7513557))));
if (((this.a.level != 'hard') || (l_was == true))) { { dynamic l_d = hxGet(HxReflect.field(hxField(this.D, 'c'), l_n__1), 4);
dynamic l_k = l_big;
dynamic l_lx = (hxGet(l_c, 2) * l_k);
dynamic l_ly = (hxGet(l_c, 3) * l_k);
this.a.halo(this.a.T(l_n__1, null), (l_x__2 + l_lx), (l_y__2 + l_ly), (14.5 * l_k), (-12966896), (-570427681), 4, ((l_d == 'e') ? 1 : ((l_d == 'm') ? 0 : (-1)))); } } } }
if ((this.J != null)) { { dynamic l_tk = ((this.ship == true) ? 1 : 0);
dynamic l_s = 74.0;
dynamic l_x__3 = l_X(this.px);
dynamic l_y__3 = l_Y(this.py);
dynamic l_rk = ((this.ship == true) ? ((HxMath.sin((this.a.now * 2.4)) * 0.07) * ((this.fx == 'storm') ? 2.5 : 1)) : ((this.go != null) ? (HxMath.sin((this.a.now * 9)) * 0.05) : 0));
this.p.save();
this.p.move(l_x__3, l_y__3);
this.p.turn(l_rk);
this.p.img('paul-tok.png', (l_tk * 200), 0, 200, 240, ((-l_s) * 0.5), ((-l_s) * 0.82), l_s, (l_s * 1.2));
this.p.restore(); } }
if (((this.fx == 'storm') && (this.fxT > 0))) { { this.a.box(0, 0, l_w, l_h, 0, 1711936560);
if ((hxMod(this.a.now, 2.3) < 0.12)) { this.a.box(0, 0, l_w, l_h, 0, 1728053232); }
this.p.begin();
{ dynamic l_g__13 = 0;
while ((l_g__13 < 60)) { dynamic l_i__3 = hxPost(l_g__13, l_g__13 = l_g__13 + 1);
dynamic l_x__4 = hxMod((((l_i__3 * 97.3) + (l_w * 4)) - (this.a.now * 200)), l_w);
dynamic l_y__4 = hxMod(((l_i__3 * 61.7) + (this.a.now * 700)), l_h);
this.p.to(l_x__4, l_y__4);
this.p.line((l_x__4 - 6), (l_y__4 + 18)); } }
this.p.stroke(1725294322, 1.3); } } else { if (((this.fxT > 0) && (this.fx == 'quake'))) { this.a.box(0, 0, l_w, l_h, 0, kg_U.al((-9815536), (0.2 * HxMath.abs(HxMath.sin((this.fxT * 20)))))); } }
if (((this.panel == '') || (this.J == null))) { { (this.ph = (this.a.top + 60));
return null; } }
dynamic l_pw = kg_U.min((l_w - 16), 720);
dynamic l_xx = ((l_w - l_pw) / 2);
dynamic l_iw2 = ((l_pw - 28) - 48);
dynamic l_fz = ((l_h < 500) ? 13.0 : 16.0);
dynamic l_fh = this.p.para(this.fact, 0, 0, l_iw2, (l_fz - 2), (-14016707), true, 0, false);
dynamic l_vh = ((this.open == true) ? this.p.para(this.panel, 0, 0, (l_pw - 28), (l_fz + 1), (-14016707), false, 0, false) : 0.0);
while ((((l_fh + l_vh) > (l_h * 0.42)) && (l_fz > 10))) { (l_fz = l_fz - 1);
(l_fh = this.p.para(this.fact, 0, 0, l_iw2, (l_fz - 2), (-14016707), true, 0, false));
(l_vh = ((this.open == true) ? this.p.para(this.panel, 0, 0, (l_pw - 28), (l_fz + 1), (-14016707), false, 0, false) : 0)); }
(this.ph = ((((this.a.top + 8) + l_fh) + l_vh) + ((this.open == true) ? 74 : 20)));
this.a.box(l_xx, (this.a.top + 8), l_pw, ((this.ph - this.a.top) - 12), 16, 1426063360);
this.a.box(l_xx, (this.a.top + 6), l_pw, ((this.ph - this.a.top) - 12), 16, (-150996761));
this.a.edge(l_xx, (this.a.top + 6), l_pw, ((this.ph - this.a.top) - 12), 16, (-3562138), 2);
this.p.para(this.fact, ((this.a.rtl == true) ? (l_xx + 62) : (l_xx + 14)), (this.a.top + 14), l_iw2, (l_fz - 2), (-9811414), true, 0, true);
if ((this.open == true)) { { this.p.para(this.panel, (l_xx + 14), ((this.a.top + 22) + l_fh), (l_pw - 28), (l_fz + 1), (-14016707), false, 0, true);
this.a.txt(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.ref, '  ·  '), this.a.T('Where next?', null)), '  '), (this.step0 + 1)), ' / '), (this.stops() - 1)), (l_w / 2), (((this.a.top + 34) + l_fh) + l_vh), 14, (-6661606), true, 0, (l_pw - 24)); } }
dynamic l_yb = (this.ph - 12);
this.a.btn(((this.open == true) ? '▲' : '▼'), ((l_w / 2) - 24), (l_yb - 4), 48, 24, () { (l_gthis.open = !(l_gthis.open == true)); }, false, null);
dynamic l_bs = 46.0;
dynamic l_by = ((l_h - this.a.bottom) - 58);
dynamic l_rx = ((this.a.rtl == true) ? 10.0 : (l_w - 56));
this.a.btn('+', l_rx, (l_by - 104), l_bs, l_bs, () { l_gthis.zoomBy(1.5); }, false, null);
this.a.btn('−', l_rx, (l_by - 52), l_bs, l_bs, () { l_gthis.zoomBy(0.66666666666666663); }, false, null);
this.a.btn('💡', l_rx, l_by, l_bs, l_bs, this.hint, true, null); }
  dynamic zoomBy(dynamic l_f) { (this.tz = kg_U.clamp((this.z * l_f), this.fit(), 4));
(this.tx = this.cx);
(this.ty = this.cy);
(this.fly = true); }
  dynamic zoom(dynamic l_f, dynamic l_x, dynamic l_y) { (this.fly = false);
dynamic l_mx = (this.cx + ((l_x - (this.a.w / 2)) / this.z));
dynamic l_my = (this.cy + ((l_y - (this.a.h / 2)) / this.z));
(this.z = kg_U.clamp((this.z * l_f), this.fit(), 4));
(this.cx = (l_mx - ((l_x - (this.a.w / 2)) / this.z)));
(this.cy = (l_my - ((l_y - (this.a.h / 2)) / this.z)));
(this.drag = false);
this.keep(); }
  dynamic down(dynamic l_x, dynamic l_y) { (this.drag = true);
(this.mvd = false);
(this.lx = l_x);
(this.ly = l_y);
(this.sx0 = l_x);
(this.sy0 = l_y); }
  dynamic sx0 = 0.0;
  dynamic sy0 = 0.0;
  dynamic move(dynamic l_x, dynamic l_y) { if (!(this.drag == true)) { return null; }
if ((kg_U.hyp((l_x - this.sx0), (l_y - this.sy0)) > 10)) { (this.mvd = true); }
if ((this.mvd == true)) { { (this.fly = false);
(this.cx = (this.cx - ((l_x - this.lx) / this.z)));
(this.cy = (this.cy - ((l_y - this.ly) / this.z)));
this.keep(); } }
(this.lx = l_x);
(this.ly = l_y); }
  dynamic up(dynamic l_x, dynamic l_y) { if (!(this.drag == true)) { return null; }
(this.drag = false);
if ((this.mvd == true)) { return null; }
dynamic l_b = '';
dynamic l_bd = 34.0;
{ dynamic l_g = 0;
dynamic l_g__1 = HxReflect.fields(hxField(this.D, 'c'));
while ((l_g < l_g__1.length)) { dynamic l_n = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_c = this.pos(l_n);
dynamic l_d = kg_U.hyp(((((hxGet(l_c, 0) - this.cx) * this.z) + (this.a.w / 2)) - l_x), ((((hxGet(l_c, 1) - this.cy) * this.z) + (this.a.h / 2)) - l_y));
if ((l_d < l_bd)) { { (l_bd = l_d);
(l_b = l_n); } } } }
if ((l_b != '')) { this.tap(l_b); } }
  dynamic key(dynamic l_k) { if (((l_k == 'wheelup') || (l_k == '+'))) { this.zoomBy(1.25); } else { if (((l_k == 'wheeldown') || (l_k == '-'))) { this.zoomBy(0.8); } else { return false; } }
return true; }
  void nw_kg_Paul(dynamic l_a) { nw_kg_Game(l_a); }
}
class kg_Sail extends kg_Stage {
  static dynamic SQ = 0.8039;
  static dynamic VOY = <dynamic>['First journey', 'Second journey', 'Third journey', 'The way to Rome'];
  static dynamic SCENE = <dynamic>['Salamis', 'Attalia', 'Seleucia', 'Neapolis', 'Athens', 'Ephesus', 'Caesarea', 'Troas', 'Miletus', 'Patara', 'Tyre', 'Sidon', 'Myra', 'Fair Havens', 'Malta', 'Syracuse', 'Rhegium', 'Puteoli'];
  static dynamic LEG = <dynamic>[<dynamic>['Paul and Barnabas speak in the synagogues, and John Mark helps them.', 'Acts 13:5', 'barnabas,mark', 'Colossians 1:15'], <dynamic>['Behind you, on Cyprus, the governor Sergius Paulus believed. Near here John Mark leaves and goes home to Jerusalem.', 'Acts 13:6-13', 'barnabas,mark', 'Galatians 2:20'], <dynamic>['Home again. In Antioch they tell how God opened the door of faith to the nations.', 'Acts 14:26-28', 'barnabas', 'Galatians 3:28'], <dynamic>['In a vision a man of Macedonia called for help. At Philippi, close by, Lydia believes and is baptised with her household.', 'Acts 16:9-15', 'silas,timothy', 'Philippians 4:4'], <dynamic>['On the Areopagus Paul speaks of the unknown God. Dionysius and Damaris believe.', 'Acts 17:16-34', 'silas,timothy', '1 Thessalonians 5:17'], <dynamic>['Priscilla and Aquila came along, and they stay here. Paul promises to come back, if God wills.', 'Acts 18:18-21', 'aquila,silas', '1 Corinthians 13:4'], <dynamic>['The long way over the open sea is done. Paul greets the church and goes on to Antioch.', 'Acts 18:22', 'silas,timothy', '1 Corinthians 13:13'], <dynamic>['Paul speaks until midnight. Young Eutychus falls from a window, and is given back alive.', 'Acts 20:6-12', 'luke,timothy', '2 Corinthians 5:17'], <dynamic>['Paul says goodbye to the elders of Ephesus. They kneel down and pray together, and weep.', 'Acts 20:17-38', 'luke,timothy', 'Ephesians 4:32'], <dynamic>['You came past Cos and Rhodes. Here Paul finds a ship that crosses over to Phoenicia.', 'Acts 21:1-2', 'luke,timothy', 'Romans 8:28'], <dynamic>['Seven days with the believers. Whole families walk with Paul to the beach, and pray with him there.', 'Acts 21:3-6', 'luke,timothy', 'Ephesians 6:1'], <dynamic>['In the house of Philip, Agabus warns Paul of chains. He is ready even to die for the Lord Jesus.', 'Acts 21:8-14', 'luke,timothy', 'Philippians 1:21'], <dynamic>['Paul is a prisoner now. Julius the centurion is kind and lets him visit his friends.', 'Acts 27:1-3', 'luke,julius', '2 Timothy 1:7'], <dynamic>['Julius finds a ship of Alexandria that sails to Italy. Everybody changes over.', 'Acts 27:4-6', 'luke,aristarchus', 'Romans 12:12'], <dynamic>['It is late in the year, and the sea is dangerous. Paul warns them, but they want to sail on.', 'Acts 27:7-12', 'luke,julius', '2 Corinthians 4:8'], <dynamic>['The ship breaks, but all 276 people reach the land alive, as the angel had promised. The islanders light a fire for them.', 'Acts 27:13-28:10', 'luke,aristarchus', 'Romans 8:38'], <dynamic>['After three months on Malta another ship took them along. They stay here for three days.', 'Acts 28:11-12', 'luke,aristarchus', 'Philippians 4:13'], <dynamic>['They wait one day for the south wind, and it comes.', 'Acts 28:13', 'luke,julius', 'Ephesians 2:8'], <dynamic>['The sea is behind you. Brothers welcome Paul, and others come out from Rome to meet him. He thanks God and takes courage.', 'Acts 28:13-16', 'luke,aristarchus', '2 Timothy 4:7']];
  static dynamic FRIEND = (() { { dynamic l_g = HxStringMap();
l_g.set('barnabas', <dynamic>['Barnabas', 'push', 'Barnabas gives everybody new courage: for a while the ship flies along.']);
l_g.set('aquila', <dynamic>['Aquila', 'push', 'Aquila, the tentmaker, mends the sail: for a while the ship flies along.']);
l_g.set('julius', <dynamic>['Julius', 'push', 'Julius lets his soldiers row: for a while the ship flies along.']);
l_g.set('silas', <dynamic>['Silas', 'calm', 'Silas sings a psalm, and the dark clouds draw back.']);
l_g.set('aristarchus', <dynamic>['Aristarchus', 'calm', 'Aristarchus prays with Paul, and the dark clouds draw back.']);
l_g.set('luke', <dynamic>['Luke', 'mend', 'Luke, the physician, cares for everybody, and the ship is mended.']);
l_g.set('timothy', <dynamic>['Timothy', 'see', 'Timothy climbs the mast and sees the bread and the letter.']);
l_g.set('mark', <dynamic>['John Mark', 'see', 'John Mark climbs the mast and sees the bread and the letter.']);
return l_g; } })();
  static dynamic FACE = (() { { dynamic l_g = HxStringMap();
l_g.set('push', '💨');
l_g.set('calm', '🌤️');
l_g.set('mend', '❤️');
l_g.set('see', '👁️');
return l_g; } })();
  static dynamic G = null;
  static dynamic GW = 0;
  static dynamic GH = 0;
  static dynamic RES = 50.0;
  static dynamic SW = 0.0;
  static dynamic SH = 0.0;
  static dynamic BOX;
  static dynamic coasts;
  static dynamic deco;
  static dynamic legs;
  static dynamic at(dynamic l_x, dynamic l_y) { return <String, dynamic>{'x': (((l_x - hxGet(kg_Sail.BOX, 0)) * 100) * 0.8039), 'y': ((hxGet(kg_Sail.BOX, 3) - l_y) * 100)}; }
  static dynamic land(dynamic l_x, dynamic l_y) { dynamic l_c = HxMath.floor((((l_x / 0.8039) / 100) * kg_Sail.RES));
dynamic l_r = HxMath.floor(((l_y / 100) * kg_Sail.RES));
if (((((l_c < 0) || (l_r < 0)) || (l_c >= kg_Sail.GW)) || (l_r >= kg_Sail.GH))) { return true; } else { return hxGet(kg_Sail.G, ((l_r * kg_Sail.GW) + l_c)); } }
  static dynamic fr(dynamic l_i) { return hxField(hxGet(kg_Sail.legs, l_i), 'out'); }
  dynamic D;
  dynamic page = '';
  dynamic n = 0;
  dynamic L = null;
  dynamic q = <String, dynamic>{'x': 0, 'y': 0};
  dynamic v = <String, dynamic>{'x': 0, 'y': 0};
  dynamic finger = null;
  dynamic head = 0.0;
  dynamic tm = 0.0;
  dynamic safe = 0.0;
  dynamic boost = 0.0;
  dynamic shk = 0.0;
  dynamic calm = 0.0;
  dynamic see = 0.0;
  dynamic hull = 3;
  dynamic eaten = <dynamic>[];
  dynamic count = 0;
  dynamic letter = false;
  dynamic cargo = true;
  dynamic left = false;
  dynamic lean = 0.0;
  dynamic creak = 3.0;
  dynamic gullT = 6.0;
  dynamic lit = false;
  dynamic helped = false;
  dynamic cx = 0.0;
  dynamic cy = 0.0;
  dynamic sc = 1.0;
  dynamic tint = '';
  dynamic kA = 0.0;
  dynamic kT = -1.0;
  dynamic clouds = <dynamic>[];
  dynamic dolphins = <dynamic>[];
  dynamic gulls = <dynamic>[];
  dynamic drops = <dynamic>[];
  dynamic foam = <dynamic>[];
  dynamic scroll;
  dynamic reg = null;
  dynamic painted = '';
  dynamic ended = false;
  dynamic load() { if ((kg_Sail.G != null)) { return null; }
dynamic l_j = this.a.json('sea');
(kg_Sail.GW = hxGet(hxField(l_j, 'grid'), 0));
(kg_Sail.GH = hxGet(hxField(l_j, 'grid'), 1));
(kg_Sail.RES = hxGet(hxField(l_j, 'grid'), 2));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(l_j, 'box');
while ((l_g__1 < l_g__2.length)) { dynamic l_b = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, (l_b * 1.0)); } }
(kg_Sail.BOX = l_g);
(kg_Sail.G = <dynamic>[]);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(l_j, 'rows');
while ((l_g__3 < l_g__4.length)) { dynamic l_row = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_v = false;
{ dynamic l_g__5 = 0;
dynamic l_g__6 = l_row;
while ((l_g__5 < l_g__6.length)) { dynamic l_k = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
dynamic l_c = l_k;
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_c;
while ((l_g__7 < l_g__8)) { dynamic l_p_ = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
HxArr.push(kg_Sail.G, l_v); } }
(l_v = !(l_v == true)); } }
while ((hxMod(kg_Sail.G.length, kg_Sail.GW) != 0)) { HxArr.push(kg_Sail.G, l_v); } } }
(kg_Sail.SW = (((kg_Sail.GW / kg_Sail.RES) * 100) * 0.8039));
(kg_Sail.SH = ((kg_Sail.GH / kg_Sail.RES) * 100));
(kg_Sail.coasts = <dynamic>[]);
{ dynamic l_g__9 = 0;
dynamic l_g__10 = hxField(l_j, 'land');
while ((l_g__9 < l_g__10.length)) { dynamic l_r = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
dynamic l_l = l_r;
dynamic l_o = <dynamic>[];
dynamic l_i = 0;
while ((l_i < l_l.length)) { dynamic l_w = kg_Sail.at((hxGet(l_l, l_i) / 100), (hxGet(l_l, (l_i + 1)) / 100));
HxArr.push(l_o, hxField(l_w, 'x'));
HxArr.push(l_o, hxField(l_w, 'y'));
(l_i = (l_i + 2)); }
HxArr.push(kg_Sail.coasts, l_o); } }
dynamic l_g__11 = <dynamic>[];
{ dynamic l_g__12 = 0;
dynamic l_g__13 = hxField(l_j, 'deco');
while ((l_g__12 < l_g__13.length)) { dynamic l_d = hxGet(l_g__13, l_g__12);
(l_g__12 = l_g__12 + 1);
dynamic l_w__1 = kg_Sail.at(hxGet(l_d, 0), hxGet(l_d, 1));
HxArr.push(l_g__11, <String, dynamic>{'x': hxField(l_w__1, 'x'), 'y': hxField(l_w__1, 'y'), 'i': hxGet(l_d, 2)}); } }
(kg_Sail.deco = l_g__11);
HxArr.sort(kg_Sail.deco, (dynamic l_a, dynamic l_b__1) { if ((hxField(l_a, 'y') < hxField(l_b__1, 'y'))) { return (-1); } else { if ((hxField(l_a, 'y') > hxField(l_b__1, 'y'))) { return 1; } else { return 0; } } });
(kg_Sail.legs = hxField(l_j, 'legs')); }
  dynamic start() { (this.a.sayY = 60);
this.load();
(this.D = this.a.kept('sail'));
if ((this.D == null)) { (this.D = <String, dynamic>{'s': <String, dynamic>{}, 'l': <String, dynamic>{}}); }
this.goHome(); }
  dynamic st(dynamic l_i) { dynamic l_x = HxReflect.field(hxField(this.D, 's'), hxAdd('', l_i));
if ((l_x == null)) { return 0; } else { return l_x; } }
  dynamic got(dynamic l_i) { return (HxReflect.field(hxField(this.D, 'l'), hxAdd('', l_i)) != null); }
  dynamic keepD() { this.a.keep('sail', this.D); }
  dynamic nGot() { dynamic l_c = 0;
{ if ((this.got(0) == true)) { (l_c = l_c + 1); }
if ((this.got(1) == true)) { (l_c = l_c + 1); }
if ((this.got(2) == true)) { (l_c = l_c + 1); }
if ((this.got(3) == true)) { (l_c = l_c + 1); }
if ((this.got(4) == true)) { (l_c = l_c + 1); }
if ((this.got(5) == true)) { (l_c = l_c + 1); }
if ((this.got(6) == true)) { (l_c = l_c + 1); }
if ((this.got(7) == true)) { (l_c = l_c + 1); }
if ((this.got(8) == true)) { (l_c = l_c + 1); }
if ((this.got(9) == true)) { (l_c = l_c + 1); }
if ((this.got(10) == true)) { (l_c = l_c + 1); }
if ((this.got(11) == true)) { (l_c = l_c + 1); }
if ((this.got(12) == true)) { (l_c = l_c + 1); }
if ((this.got(13) == true)) { (l_c = l_c + 1); }
if ((this.got(14) == true)) { (l_c = l_c + 1); }
if ((this.got(15) == true)) { (l_c = l_c + 1); }
if ((this.got(16) == true)) { (l_c = l_c + 1); }
if ((this.got(17) == true)) { (l_c = l_c + 1); }
if ((this.got(18) == true)) { (l_c = l_c + 1); } }
return l_c; }
  dynamic goHome() { (this.page = '');
(this.hx = <dynamic>[<String, dynamic>{'t': hxAdd('📜 ', this.a.T('My letters of Saint Paul: {0} of 19', <dynamic>[this.nGot()])), 'f': this.letters}]);
(this.sy = 0);
super.goHome(); }
  dynamic letters() { (this.page = 'letters');
(this.sy = 0);
(this.hx = <dynamic>[<String, dynamic>{'t': hxAdd('⛵ ', this.a.T('Back to the harbours', null)), 'f': this.goHome}]);
this.a.touch(); }
  dynamic back() { if (((this.home == true) && (this.page != ''))) { { this.goHome();
return true; } }
return super.back(); }
  dynamic lead() { dynamic l_all = true;
{ if ((this.st(0) == 0)) { (l_all = false); }
if ((this.st(1) == 0)) { (l_all = false); }
if ((this.st(2) == 0)) { (l_all = false); }
if ((this.st(3) == 0)) { (l_all = false); }
if ((this.st(4) == 0)) { (l_all = false); }
if ((this.st(5) == 0)) { (l_all = false); }
if ((this.st(6) == 0)) { (l_all = false); }
if ((this.st(7) == 0)) { (l_all = false); }
if ((this.st(8) == 0)) { (l_all = false); }
if ((this.st(9) == 0)) { (l_all = false); }
if ((this.st(10) == 0)) { (l_all = false); }
if ((this.st(11) == 0)) { (l_all = false); }
if ((this.st(12) == 0)) { (l_all = false); }
if ((this.st(13) == 0)) { (l_all = false); }
if ((this.st(14) == 0)) { (l_all = false); }
if ((this.st(15) == 0)) { (l_all = false); }
if ((this.st(16) == 0)) { (l_all = false); }
if ((this.st(17) == 0)) { (l_all = false); }
if ((this.st(18) == 0)) { (l_all = false); } }
return hxAdd(this.a.T('Sail the great sea from harbour to harbour, through wind and storm', null), ((l_all == true) ? hxAdd('\n', this.a.T('You have sailed every way of Saint Paul.', null)) : '')); }
  dynamic cells() { dynamic l_gthis = this;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 19)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_l = hxGet(kg_Sail.legs, l_i);
dynamic l_k = l_i;
dynamic l_lock = (((l_i > 0) && (hxField(hxGet(kg_Sail.legs, (l_i - 1)), 'v') == hxField(l_l, 'v'))) && (this.st((l_i - 1)) == 0));
HxArr.push(l_g, <String, dynamic>{'name': this.a.T(hxField(l_l, 'to'), null), 'sub': this.a.T('from {0}', <dynamic>[this.a.T(kg_Sail.fr(l_k), null)]), 'stars': this.st(l_i), 'lock': l_lock, 'mark': ((this.got(l_i) == true) ? '📜' : null), 'pic': (dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { l_gthis.harbour(hxField(l_l, 'to'), l_x, l_y, l_w, l_h); }, 'f': () { l_gthis.sail(l_k); }, 'head': (((l_i == 0) || (hxField(hxGet(kg_Sail.legs, (l_i - 1)), 'v') != hxField(l_l, 'v'))) ? this.a.T(hxGet(kg_Sail.VOY, hxField(l_l, 'v')), null) : null)}); } }
return l_g; }
  dynamic harbour(dynamic l_nm, dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_i = HxArr.indexOf(kg_Sail.SCENE, l_nm, null);
if ((l_i < 0)) { (l_i = 0); }
this.p.img('harbours.jpg', ((hxMod(l_i, 3) * 480) + 1), ((hxInt((l_i / 3)) * 270) + 1), 478, 268, l_x, l_y, l_w, l_h); }
  dynamic verse(dynamic l_r) { dynamic l_j = this.a.json('verses');
dynamic l_x = ((l_j == null) ? null : HxReflect.field(l_j, l_r));
if ((l_x == null)) { return <dynamic>['', l_r]; } else { return <dynamic>[hxGet(l_x, 0), hxGet(l_x, 1)]; } }
  dynamic refr(dynamic l_r) { dynamic l_j = this.a.json('verses');
dynamic l_m = ((l_j == null) ? null : HxReflect.field(l_j, '§r'));
dynamic l_x = ((l_m == null) ? null : HxReflect.field(l_m, l_r));
if ((l_x == null)) { return l_r; } else { return l_x; } }
  dynamic drawHome(dynamic l_w, dynamic l_h) { if ((this.page == '')) { { super.drawHome(l_w, l_h);
return null; } }
this.p.begin();
this.p.round(0, 0, l_w, l_h, 0);
this.p.grad(false, 0, 0, 0, l_h, <dynamic>[(-527873), (-2333)], <dynamic>[0, 1], false);
dynamic l_cw = kg_U.min((l_w - 28), 620);
dynamic l_x = ((l_w - l_cw) / 2);
dynamic l_y = ((this.a.top + 18) - this.sy);
(l_y = (l_y + (this.p.para(this.a.T('Every crossing hides a letter with a verse of Saint Paul.', null), (l_x + 50), l_y, (l_cw - 100), 18, (-12901272), true, 0, true) + 14)));
this.a.btn(hxField(hxGet(this.hx, 0), 't'), ((l_w / 2) - 150), l_y, 300, 44, hxField(hxGet(this.hx, 0), 'f'), false, null);
(l_y = (l_y + 60));
{ dynamic l_g = 0;
while ((l_g < 19)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_g__1 = this.got(l_i);
dynamic l_vv = this.verse(hxGet(hxGet(kg_Sail.LEG, l_i), 3));
dynamic l_s = ((l_g__1 == true) ? hxGet(l_vv, 0) : hxAdd('📜 ', this.a.T('Still in the sea between {0} and {1}', <dynamic>[this.a.T(kg_Sail.fr(l_i), null), this.a.T(hxField(hxGet(kg_Sail.legs, l_i), 'to'), null)])));
dynamic l_hh = (this.p.para(l_s, 0, 0, (l_cw - 32), 16, (-14016707), false, 0, false) + ((l_g__1 == true) ? 46 : 24));
if (((l_y < l_h) && ((l_y + l_hh) > 0))) { { this.a.box(l_x, l_y, l_cw, l_hh, 12, ((l_g__1 == true) ? (-526) : 1728053247));
this.a.edge(l_x, l_y, l_cw, l_hh, 12, (-1913190), 1.5);
this.p.para(l_s, (l_x + 16), (l_y + 11), (l_cw - 32), 16, ((l_g__1 == true) ? (-14016707) : (-6647638)), false, 0, true);
if ((l_g__1 == true)) { this.a.txt(hxGet(l_vv, 1), (l_w / 2), ((l_y + l_hh) - 16), 14, (-6661606), true, null, null); } } }
(l_y = (l_y + (l_hh + 10))); } }
(this.smax = kg_U.max(0, ((((l_y + this.sy) + this.a.bottom) + 12) - l_h)));
(this.sy = kg_U.clamp(this.sy, 0, this.smax)); }
  dynamic sail(dynamic l_i) { dynamic l_gthis = this;
(this.n = l_i);
dynamic l_l = hxGet(kg_Sail.legs, l_i);
dynamic l_len = (hxField(l_l, 'len') * 100);
dynamic l_sto = (kg_Sail.fr(l_i) == 'Fair Havens');
dynamic l_pts; l_pts = (dynamic l_z) { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_z.length)) { dynamic l_w = hxGet(l_z, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, kg_Sail.at(hxGet(l_w, 0), hxGet(l_w, 1))); } }
return l_g; };
(this.L = <String, dynamic>{'v': hxField(l_l, 'v'), 'out': kg_Sail.fr(l_i), 'to': hxField(l_l, 'to'), 'a': kg_Sail.at(hxGet(hxField(l_l, 'a'), 0), hxGet(hxField(l_l, 'a'), 1)), 'b': kg_Sail.at(hxGet(hxField(l_l, 'b'), 0), hxGet(hxField(l_l, 'b'), 1)), 'len': l_len, 'way': l_pts(hxField(l_l, 'way')), 'food': l_pts(hxField(l_l, 'food')), 'storm': l_sto, 'speed': (l_len / kg_U.clamp((l_len * 0.07), 22, 58)), 'view': kg_U.clamp((l_len * 0.85), 190, 400), 'wind': ((l_sto == true) ? 2.75 : ((kg_Sail.fr(l_i) == 'Rhegium') ? -1.7 : hxGet(<dynamic>[0.7, 0.9, 0.5, 1.1, 0.8], hxMod(l_i, 5))))});
dynamic l_R = kg_U.rng((this.n + 11));
dynamic l_w3 = hxGet(hxField(this.L, 'way'), hxInt(kg_U.min(3, (hxField(this.L, 'way').length - 1))));
(this.q = <String, dynamic>{'x': hxField(hxField(this.L, 'a'), 'x'), 'y': hxField(hxField(this.L, 'a'), 'y')});
(this.v = <String, dynamic>{'x': 0, 'y': 0});
(this.finger = null);
(this.head = HxMath.atan2((hxField(l_w3, 'y') - hxField(hxField(this.L, 'a'), 'y')), (hxField(l_w3, 'x') - hxField(hxField(this.L, 'a'), 'x'))));
(this.tm = (this.safe = (this.boost = (this.shk = (this.calm = (this.see = (this.lean = 0)))))));
(this.hull = 3);
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(this.L, 'food');
while ((l_g__3 < l_g__4.length)) { dynamic l_p_ = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, false); } }
(this.eaten = l_g__2);
(this.count = 0);
(this.letter = false);
(this.cargo = true);
(this.left = false);
(this.creak = 3);
(this.gullT = 6);
(this.lit = false);
(this.helped = false);
(this.cx = hxField(this.q, 'x'));
(this.cy = hxField(this.q, 'y'));
(this.ended = false);
(this.over = false);
(this.kT = (-1));
(this.clouds = <dynamic>[]);
(this.dolphins = <dynamic>[]);
(this.gulls = <dynamic>[]);
(this.foam = <dynamic>[]);
(this.tint = ((l_sto == true) ? 'storm' : hxGet(<dynamic>['', 'dawn', '', 'dusk', ''], hxMod(((this.n * 2) + 1), 5))));
dynamic l_wp; l_wp = (dynamic l_k) { return hxGet(hxField(l_gthis.L, 'way'), kg_U.clampI(HxMath.floor((hxField(l_gthis.L, 'way').length * l_k)), 0, (hxField(l_gthis.L, 'way').length - 1))); };
dynamic l_near; l_near = (dynamic l_k__1, dynamic l_far) { { dynamic l_g__5 = 0;
while ((l_g__5 < 60)) { dynamic l_p___1 = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_w__1 = l_wp(l_k__1);
dynamic l_an = (l_R() * 6.283185307179586);
dynamic l_d = (l_far * l_R());
dynamic l_z__1 = <String, dynamic>{'x': (hxField(l_w__1, 'x') + (HxMath.cos(l_an) * l_d)), 'y': (hxField(l_w__1, 'y') + (HxMath.sin(l_an) * l_d))};
if (!(kg_Sail.land(hxField(l_z__1, 'x'), hxField(l_z__1, 'y')) == true)) { return l_z__1; } } }
return l_wp(l_k__1); };
if ((this.n > 0)) { { dynamic l_g__6 = 0;
dynamic l_g__7 = hxInt(kg_U.min(((l_sto == true) ? 5 : 3), hxInt((l_len / 130))));
while ((l_g__6 < l_g__7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_z__2 = l_near((0.3 + ((0.5 * l_i__1) / 3)), 45);
HxArr.push(this.clouds, <String, dynamic>{'x': hxField(l_z__2, 'x'), 'y': hxField(l_z__2, 'y'), 's': (15 + (l_R() * 10)), 'f': (l_R() * 6)}); } } }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = ((l_len > 180) ? 2 : 1);
while ((l_g__8 < l_g__9)) { dynamic l_i__2 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
HxArr.push(this.dolphins, l_near((0.4 + (0.3 * l_i__2)), 26)); } }
dynamic l_bq = null;
dynamic l_bd = -1.0;
{ dynamic l_g__10 = 0;
while ((l_g__10 < 90)) { dynamic l_p___2 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
dynamic l_z__3 = l_near((0.25 + (0.5 * l_R())), (hxField(this.L, 'view') * 0.3));
dynamic l_ok = true;
{ if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(0) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(0) * 9))) == true)) { (l_ok = false); }
if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(1) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(1) * 9))) == true)) { (l_ok = false); }
if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(2) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(2) * 9))) == true)) { (l_ok = false); }
if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(3) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(3) * 9))) == true)) { (l_ok = false); }
if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(4) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(4) * 9))) == true)) { (l_ok = false); }
if ((kg_Sail.land((hxField(l_z__3, 'x') + (HxMath.cos(5) * 9)), (hxField(l_z__3, 'y') + (HxMath.sin(5) * 9))) == true)) { (l_ok = false); } }
if (!(l_ok == true)) { continue; }
dynamic l_d__1 = 1e9;
{ dynamic l_g__11 = 0;
dynamic l_g__12 = hxField(this.L, 'way');
while ((l_g__11 < l_g__12.length)) { dynamic l_w__2 = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
(l_d__1 = kg_U.min(l_d__1, kg_U.hyp((hxField(l_w__2, 'x') - hxField(l_z__3, 'x')), (hxField(l_w__2, 'y') - hxField(l_z__3, 'y'))))); } }
if (((l_d__1 > l_bd) && (l_d__1 < (hxField(this.L, 'view') * 0.24)))) { { (l_bd = l_d__1);
(l_bq = l_z__3); } } } }
(this.scroll = ((l_bq == null) ? l_near(0.5, 20) : l_bq));
dynamic l_g__13 = <dynamic>[];
{ dynamic l_g__14 = 0;
while ((l_g__14 < 80)) { dynamic l_p___3 = hxPost(l_g__14, l_g__14 = l_g__14 + 1);
HxArr.push(l_g__13, <dynamic>[HxMath.random(), HxMath.random()]); } }
(this.drops = l_g__13);
(this.home = false);
(this.run = true);
(this.painted = '');
this.a.shut();
dynamic l_first = true;
{ if ((this.st(0) > 0)) { (l_first = false); }
if ((this.st(1) > 0)) { (l_first = false); }
if ((this.st(2) > 0)) { (l_first = false); }
if ((this.st(3) > 0)) { (l_first = false); }
if ((this.st(4) > 0)) { (l_first = false); }
if ((this.st(5) > 0)) { (l_first = false); }
if ((this.st(6) > 0)) { (l_first = false); }
if ((this.st(7) > 0)) { (l_first = false); }
if ((this.st(8) > 0)) { (l_first = false); }
if ((this.st(9) > 0)) { (l_first = false); }
if ((this.st(10) > 0)) { (l_first = false); }
if ((this.st(11) > 0)) { (l_first = false); }
if ((this.st(12) > 0)) { (l_first = false); }
if ((this.st(13) > 0)) { (l_first = false); }
if ((this.st(14) > 0)) { (l_first = false); }
if ((this.st(15) > 0)) { (l_first = false); }
if ((this.st(16) > 0)) { (l_first = false); }
if ((this.st(17) > 0)) { (l_first = false); }
if ((this.st(18) > 0)) { (l_first = false); } }
this.a.say(((l_sto == true) ? this.a.T('A storm! Follow the lightning to Malta. Tap the ship to throw the cargo overboard.', null) : (((this.n == 0) || (l_first == true)) ? this.a.T('Hold your finger where the ship should go. With the wind it is fast, against it slow.', null) : ((hxMod(this.n, 2) == 1) ? this.a.T('Collect the bread, and look for the letter in the sea. Rocks hurt the ship.', null) : this.a.T('Tap the ship: a friend on board helps you once.', null)))), 7); }
  dynamic help() { return this.a.T('Hold your finger where the ship should go. Tap the ship: a friend on board helps you once.', null); }
  dynamic info() { if ((this.home == true)) { return ''; } else { return hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('To {0}', <dynamic>[this.a.T(hxField(this.L, 'to'), null)]), '\n'), this.a.T('Bread {0} of 3', <dynamic>[this.count])), ' · '), this.a.T('Letter', null)), ' '), ((this.letter == true) ? '✓' : '–')); } }
  dynamic menu() { dynamic l_gthis = this;
if ((this.home == true)) { return <dynamic>[]; } else { return <dynamic>[<String, dynamic>{'t': hxAdd('↻ ', this.a.T('Start again', null)), 'f': () { l_gthis.sail(l_gthis.n); }}, <String, dynamic>{'t': hxAdd('⛵ ', this.a.T('Back to the harbours', null)), 'f': this.goHome}]; } }
  dynamic wind() { return ((hxField(this.L, 'wind') + (0.45 * HxMath.sin(((this.tm * 0.21) + this.n)))) + ((hxField(this.L, 'storm') == true) ? (0.5 * HxMath.sin((this.tm * 0.6))) : 0)); }
  dynamic cl(dynamic l_c) { dynamic l_o = ((this.calm > 0) ? (1 + ((1 - kg_U.min(1, (HxMath.abs((this.calm - 6)) / 6))) * 4)) : 1.0);
return <String, dynamic>{'x': (hxField(l_c, 'x') + (((HxMath.cos(((this.tm * 0.35) + hxField(l_c, 'f'))) * hxField(l_c, 's')) * 1.5) * l_o)), 'y': (hxField(l_c, 'y') + (((HxMath.sin(((this.tm * 0.27) + hxField(l_c, 'f'))) * hxField(l_c, 's')) * 1.2) * l_o))}; }
  dynamic inCloud() { if ((this.calm > 0)) { return false; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.clouds;
while ((l_g < l_g__1.length)) { dynamic l_c = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_o = this.cl(l_c);
if ((kg_U.hyp((hxField(l_o, 'x') - hxField(this.q, 'x')), (hxField(l_o, 'y') - hxField(this.q, 'y'))) < hxField(l_c, 's'))) { return true; } } }
return false; }
  dynamic flash() { if ((hxField(this.L, 'storm') == true)) { return (hxMod(this.tm, 5) < 1.7); } else { return false; } }
  dynamic world(dynamic l_f) { return <String, dynamic>{'x': (((hxField(l_f, 'x') - (this.a.w / 2)) / this.sc) + this.cx), 'y': (((hxField(l_f, 'y') - (this.a.h / 2)) / this.sc) + this.cy)}; }
  dynamic d2(dynamic l_b) { return kg_U.hyp((hxField(l_b, 'x') - hxField(this.q, 'x')), (hxField(l_b, 'y') - hxField(this.q, 'y'))); }
  dynamic press(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
dynamic l_w = this.world(<String, dynamic>{'x': l_x, 'y': l_y});
if ((this.d2(l_w) < kg_U.max((hxField(this.L, 'view') * 0.06), (30 / this.sc)))) { { this.aboard();
return null; } }
(this.finger = <String, dynamic>{'x': l_x, 'y': l_y}); }
  dynamic drag(dynamic l_x, dynamic l_y) { if ((this.finger != null)) { (this.finger = <String, dynamic>{'x': l_x, 'y': l_y}); } }
  dynamic release(dynamic l_x, dynamic l_y) { (this.finger = null); }
  dynamic key(dynamic l_k) { if ((this.home == true)) { return super.key(l_k); }
dynamic l_g = HxStringMap();
l_g.set('ArrowLeft', 3.141592653589793);
l_g.set('ArrowRight', 0.0);
l_g.set('ArrowUp', -1.57079632679489656);
l_g.set('ArrowDown', 1.57079632679489656);
dynamic l_d = l_g;
if (((l_k == ' ') || (l_k == 'Enter'))) { { this.aboard();
return true; } }
if (!(l_d.exists(l_k) == true)) { return false; }
(this.kA = l_d.get(l_k));
(this.kT = (this.tm + 0.6));
return true; }
  dynamic aboard() { dynamic l_gthis = this;
if (((hxField(this.L, 'storm') == true) && (this.cargo == true))) { { (this.cargo = false);
this.a.sound('splash', null);
this.a.say(this.a.T('The cargo is gone, and the ship is lighter.', null), 3);
{ HxArr.push(this.foam, <String, dynamic>{'x': (hxField(this.q, 'x') + (-6)), 'y': (hxField(this.q, 'y') + 7), 't': 0, 'l': 5, 'box': true});
HxArr.push(this.foam, <String, dynamic>{'x': hxField(this.q, 'x'), 'y': (hxField(this.q, 'y') + 7), 't': 0, 'l': 5, 'box': true});
HxArr.push(this.foam, <String, dynamic>{'x': (hxField(this.q, 'x') + 6), 'y': (hxField(this.q, 'y') + 7), 't': 0, 'l': 5, 'box': true}); }
return null; } }
if ((this.helped == true)) { { this.a.say(this.a.T('Your friend has already helped on this crossing.', null), 2);
return null; } }
dynamic l_who = HxStr.split(hxGet(hxGet(kg_Sail.LEG, this.n), 2), ',');
if ((l_who.length == 1)) { { this.friend(hxGet(l_who, 0));
return null; } }
(this.finger = null);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_who.length)) { dynamic l_id = hxGet(l_who, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_k = l_id;
HxArr.push(l_g, <String, dynamic>{'t': hxAdd(hxAdd(kg_Sail.FACE.get(hxGet(kg_Sail.FRIEND.get(l_k), 1)), ' '), this.a.T(hxGet(kg_Sail.FRIEND.get(l_k), 0), null)), 'f': () { l_gthis.a.shut();
l_gthis.friend(l_k); }, 'main': true}); } }
dynamic l_b = l_g;
HxArr.push(l_b, <String, dynamic>{'t': this.a.T('Not now', null), 'f': this.a.shut, 'main': false});
this.a.show('⛵', this.a.T('Who should help you?', null), '', l_b, this.a.shut, null); }
  dynamic friend(dynamic l_id) { (this.helped = true);
dynamic l_w = kg_Sail.FRIEND.get(l_id);
this.a.sound('good', null);
this.a.say(this.a.T(hxGet(l_w, 2), null), 4.5);
{ final s_6 = hxGet(l_w, 1); if (s_6 == 'calm') { (this.calm = 12); } else if (s_6 == 'mend') { (this.hull = 3); } else if (s_6 == 'push') { (this.boost = 9); } else { (this.see = 22); } } }
  dynamic play(dynamic l_dt) { if ((this.ended == true)) { return true; }
dynamic l_k = HxMath.ceil((l_dt / 0.02));
if ((l_k < 1)) { (l_k = 1); }
{ dynamic l_g = 0;
dynamic l_g__1 = l_k;
while ((l_g < l_g__1)) { dynamic l_p_ = hxPost(l_g, l_g = l_g + 1);
if (!(this.ended == true)) { this.go((l_dt / l_k)); } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.gulls;
while ((l_g__2 < l_g__3.length)) { dynamic l_u = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
(hxPut(l_u, 'x', (hxField(l_u, 'x') + (hxField(l_u, 'v') * l_dt)))); } }
if (!(this.ended == true)) { this.hear(); }
return true; }
  dynamic go(dynamic l_dt) { (this.tm = (this.tm + l_dt));
(this.safe = kg_U.max(0, (this.safe - l_dt)));
(this.boost = kg_U.max(0, (this.boost - l_dt)));
(this.shk = kg_U.max(0, (this.shk - l_dt)));
(this.calm = kg_U.max(0, (this.calm - l_dt)));
(this.see = kg_U.max(0, (this.see - l_dt)));
dynamic l_want = HxMath.NaN;
if ((this.finger != null)) { { dynamic l_f = this.world(this.finger);
if ((this.d2(l_f) > 4)) { (l_want = HxMath.atan2((hxField(l_f, 'y') - hxField(this.q, 'y')), (hxField(l_f, 'x') - hxField(this.q, 'x')))); } } } else { if ((this.kT > this.tm)) { (l_want = this.kA); } }
dynamic l_has = !(HxMath.isNaN(l_want) == true);
dynamic l_gx = 0.0;
dynamic l_gy = 0.0;
dynamic l_W = this.wind();
dynamic l_sto = ((hxField(this.L, 'storm') == true) && (this.calm <= 0));
if ((l_has == true)) { { dynamic l_d = HxMath.atan2(HxMath.sin((l_want - this.head)), HxMath.cos((l_want - this.head)));
(this.head = (this.head + kg_U.clamp(l_d, (-2.6 * l_dt), (2.6 * l_dt))));
dynamic l_s = ((hxField(this.L, 'speed') * ((this.boost > 0) ? 1.45 : (0.7 + (0.3 * HxMath.cos((this.head - l_W)))))) * (() { if ((hxField(this.L, 'storm') == true)) { { 
return ((this.cargo == true) ? 0.82 : 1.12); } } else { return 1; } })());
(l_gx = (HxMath.cos(this.head) * l_s));
(l_gy = (HxMath.sin(this.head) * l_s)); } }
dynamic l_ic = this.inCloud();
if (((l_ic == true) || ((l_sto == true) && (l_has == true)))) { { dynamic l_pw = (hxField(this.L, 'speed') * ((l_ic == true) ? 0.5 : 0.18));
(l_gx = (l_gx + (HxMath.cos(l_W) * l_pw)));
(l_gy = (l_gy + (HxMath.sin(l_W) * l_pw))); } }
dynamic l_e = (1 - HxMath.exp((-3.2 * l_dt)));
(hxPut(this.v, 'x', (hxField(this.v, 'x') + ((l_gx - hxField(this.v, 'x')) * l_e))));
(hxPut(this.v, 'y', (hxField(this.v, 'y') + ((l_gy - hxField(this.v, 'y')) * l_e))));
dynamic l_nx = (hxField(this.q, 'x') + (hxField(this.v, 'x') * l_dt));
dynamic l_ny = (hxField(this.q, 'y') + (hxField(this.v, 'y') * l_dt));
dynamic l_sp = kg_U.hyp(hxField(this.v, 'x'), hxField(this.v, 'y'));
if ((kg_Sail.land(l_nx, l_ny) == true)) { { if (((this.safe <= 0) && (l_sp > (hxField(this.L, 'speed') * 0.3)))) { { hxPost(this.hull, this.hull = this.hull - 1);
(this.safe = 2.6);
(this.shk = 0.5);
this.a.sound('hit', null);
if ((this.hull > 0)) { this.a.say(((this.hull == 2) ? this.a.T('A rock! Stay away from the shore.', null) : this.a.T('One more rock and the ship must be repaired.', null)), 2.5); } else { { this.finish(false);
return null; } } } }
if (!(kg_Sail.land((hxField(this.q, 'x') + (hxField(this.v, 'x') * l_dt)), hxField(this.q, 'y')) == true)) { { (hxPut(this.v, 'x', (hxField(this.v, 'x') * 0.7)));
(hxPut(this.v, 'y', 0)); } } else { if (!(kg_Sail.land(hxField(this.q, 'x'), (hxField(this.q, 'y') + (hxField(this.v, 'y') * l_dt))) == true)) { { (hxPut(this.v, 'y', (hxField(this.v, 'y') * 0.7)));
(hxPut(this.v, 'x', 0)); } } else { { (hxPut(this.v, 'x', (hxField(this.v, 'x') * -.5)));
(hxPut(this.v, 'y', (hxField(this.v, 'y') * -.5))); } } }
(l_nx = (hxField(this.q, 'x') + (hxField(this.v, 'x') * l_dt)));
(l_ny = (hxField(this.q, 'y') + (hxField(this.v, 'y') * l_dt)));
if (!(kg_Sail.land(l_nx, l_ny) == true)) { { (hxPut(this.q, 'x', l_nx));
(hxPut(this.q, 'y', l_ny)); } } } } else { { (hxPut(this.q, 'x', l_nx));
(hxPut(this.q, 'y', l_ny)); } }
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.L, 'food').length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((!(hxGet(this.eaten, l_i) == true) && (this.d2(hxGet(hxField(this.L, 'food'), l_i)) < kg_U.max(9, (hxField(this.L, 'view') * 0.032))))) { { (hxSet(this.eaten, l_i, true));
hxPost(this.count, this.count = this.count + 1);
this.a.sound('collect', null); } } } }
if ((!(this.letter == true) && (this.d2(this.scroll) < kg_U.max(9, (hxField(this.L, 'view') * 0.034))))) { { (this.letter = true);
this.a.sound('letter', null);
this.a.say(this.a.T('A letter of Saint Paul! You can read it in the harbour.', null), 3); } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.dolphins;
while ((l_g__2 < l_g__3.length)) { dynamic l_d__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((this.d2(l_d__1) < 11) && (this.boost < 2))) { { (this.boost = 4);
this.a.sound('dolphin', null);
this.a.sound('splash', 0.6); } } } }
if ((HxMath.random() < (((l_dt * 14) * l_sp) / hxField(this.L, 'speed')))) { { dynamic l_an = HxMath.atan2(hxField(this.v, 'y'), hxField(this.v, 'x'));
HxArr.push(this.foam, <String, dynamic>{'x': ((hxField(this.q, 'x') - (HxMath.cos(l_an) * 7)) + ((HxMath.random() - 0.5) * 3)), 'y': (((hxField(this.q, 'y') + 4) - (HxMath.sin(l_an) * 7)) + ((HxMath.random() - 0.5) * 3)), 't': 0, 'l': 1.6, 'box': false}); } }
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.foam;
while ((l_g__4 < l_g__5.length)) { dynamic l_f__1 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
(hxPut(l_f__1, 't', (hxField(l_f__1, 't') + l_dt))); } }
dynamic l_g__6 = <dynamic>[];
{ dynamic l_g__7 = 0;
dynamic l_g__8 = this.foam;
while ((l_g__7 < l_g__8.length)) { dynamic l_v = hxGet(l_g__8, l_g__7);
(l_g__7 = l_g__7 + 1);
if ((hxField(l_v, 't') < hxField(l_v, 'l'))) { HxArr.push(l_g__6, l_v); } } }
(this.foam = l_g__6);
if ((HxMath.abs(hxField(this.v, 'x')) > 1.5)) { (this.left = (hxField(this.v, 'x') < 0)); }
(this.lean = (this.lean + ((((kg_U.clamp((hxField(this.v, 'y') / hxField(this.L, 'speed')), (-1), 1) * 0.22) * ((this.left == true) ? (-1) : 1)) - this.lean) * kg_U.min(1, (5 * l_dt)))));
if ((this.d2(hxField(this.L, 'b')) < 9)) { this.finish(true); } }
  dynamic hear() { this.a.loop(((hxField(this.L, 'storm') == true) ? 'tune2' : 'tune1'), ((hxField(this.L, 'storm') == true) ? 0.25 : 0.4));
if ((this.tm > this.creak)) { { dynamic l_w = ((hxField(this.L, 'storm') == true) || (this.inCloud() == true));
(this.creak = ((this.tm + ((l_w == true) ? 2 : 5)) + (HxMath.random() * 5)));
if ((kg_U.hyp(hxField(this.v, 'x'), hxField(this.v, 'y')) > (hxField(this.L, 'speed') * 0.2))) { this.a.sound('creak', 0.7); } } }
dynamic l_r = (kg_U.clamp((kg_U.hyp(hxField(this.v, 'x'), hxField(this.v, 'y')) / hxField(this.L, 'speed')), 0, 1.3) / 1.3);
dynamic l_wild = ((hxField(this.L, 'storm') == true) || (this.inCloud() == true));
this.a.loop('sea', kg_U.min(1, ((0.35 + (0.5 * l_r)) * ((hxField(this.L, 'storm') == true) ? 1.4 : 1))));
this.a.loop('wind', ((l_wild == true) ? 1 : (0.15 + (0.25 * l_r))));
this.a.loop('rain', ((hxField(this.L, 'storm') == true) ? 1 : ((this.inCloud() == true) ? 0.6 : 0)));
if ((!(hxField(this.L, 'storm') == true) && (this.tm > this.gullT))) { { this.a.sound('gull', 0.7);
(this.gullT = ((this.tm + 7) + (HxMath.random() * 10)));
dynamic l_gl = (HxMath.random() < 0.5);
HxArr.push(this.gulls, <String, dynamic>{'x': (this.cx + (((((l_gl == true) ? (-1) : 1) * this.a.w) / this.sc) * 0.6)), 'y': (this.cy - ((this.a.h / this.sc) * (HxMath.random() * 0.35))), 'v': ((l_gl == true) ? 16 : (-16))});
if ((this.gulls.length > 4)) { HxArr.shift(this.gulls); } } }
if (((this.flash() == true) && !(this.lit == true))) { this.a.sound('thunder', null); }
(this.lit = this.flash()); }
  dynamic finish(dynamic l_ok) { dynamic l_gthis = this;
(this.ended = true);
(this.over = true);
(this.run = false);
this.p.still();
this.a.sound(((l_ok == true) ? 'bell' : 'sad'), null);
dynamic l_s = (!(l_ok == true) ? 0 : ((1 + ((this.hull == 3) ? 1 : 0)) + ((this.count == 3) ? 1 : 0)));
dynamic l_i = this.n;
this.a.after(0.7, () { if (((!(l_gthis.home == true) && (l_gthis.n == l_i)) && (l_gthis.ended == true))) { l_gthis.done(l_ok, l_s); } }); }
  dynamic done(dynamic l_ok, dynamic l_s) { dynamic l_gthis = this;
if (((this.letter == true) && (l_ok == true))) { HxReflect.setField(hxField(this.D, 'l'), hxAdd('', this.n), 1); }
if ((l_s > this.st(this.n))) { HxReflect.setField(hxField(this.D, 's'), hxAdd('', this.n), l_s); }
this.keepD();
dynamic l_i = this.n;
if (!(l_ok == true)) { { this.a.show('🔨', this.a.T('The ship needs repair. Nobody is hurt.', null), '', <dynamic>[<String, dynamic>{'t': hxAdd('↻ ', this.a.T('Try again', null)), 'f': () { l_gthis.sail(l_i); }, 'main': true}, <String, dynamic>{'t': this.a.T('Back to the harbours', null), 'f': this.goHome, 'main': false}], this.goHome, null);
return null; } }
dynamic l_c = 0;
dynamic l_c3 = 0;
{ dynamic l_g = 0;
while ((l_g < 19)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
if ((this.st(l_k) > 0)) { (l_c = l_c + 1); }
if ((this.st(l_k) == 3)) { (l_c3 = l_c3 + 1); } } }
dynamic l_nw = this.prize(l_c, 19, l_c3);
if ((l_s == 3)) { this.a.confetti(); }
dynamic l_x = this.verse(hxGet(hxGet(kg_Sail.LEG, this.n), 3));
dynamic l_b = <dynamic>[];
dynamic l_to = hxField(this.L, 'to');
if (((this.n < 18) && (hxField(hxGet(kg_Sail.legs, (this.n + 1)), 'v') == hxField(this.L, 'v')))) { HxArr.push(l_b, <String, dynamic>{'t': hxAdd('⛵ ', this.a.T('Sail on to {0}', <dynamic>[this.a.T(hxField(hxGet(kg_Sail.legs, (this.n + 1)), 'to'), null)])), 'f': () { l_gthis.sail((l_i + 1)); }, 'main': true}); }
if (((l_s < 3) || !(this.letter == true))) { HxArr.push(l_b, <String, dynamic>{'t': hxAdd('↻ ', this.a.T('Sail this way again', null)), 'f': () { l_gthis.sail(l_i); }, 'main': false}); }
HxArr.push(l_b, <String, dynamic>{'t': this.a.T('Back to the harbours', null), 'f': this.goHome, 'main': (l_b.length == 0)});
this.a.show('', this.a.T(l_to, null), hxAdd(hxAdd(hxAdd(hxAdd(this.a.T(hxGet(hxGet(kg_Sail.LEG, this.n), 0), null), '\n'), this.refr(hxGet(hxGet(kg_Sail.LEG, this.n), 1))), ((this.letter == true) ? hxAdd(hxAdd(hxAdd('\n\n📜 ', hxGet(l_x, 0)), '\n'), hxGet(l_x, 1)) : '')), ((l_nw == true) ? hxAdd('\n\n🏆 ', this.a.T('You earned a new trophy!', null)) : '')), l_b, this.goHome, <String, dynamic>{'h': 190, 'd': (dynamic l_x__1, dynamic l_y, dynamic l_w) { dynamic l_ww = kg_U.min(l_w, 250);
dynamic l_hh = (l_ww * 0.5625);
l_gthis.p.save();
l_gthis.p.begin();
l_gthis.p.round((l_x__1 + ((l_w - l_ww) / 2)), l_y, l_ww, l_hh, 12);
l_gthis.p.clip(false);
l_gthis.harbour(l_to, (l_x__1 + ((l_w - l_ww) / 2)), l_y, l_ww, l_hh);
l_gthis.p.restore();
l_gthis.stars(l_s, (l_x__1 + (l_w / 2)), ((l_y + l_hh) + 24), 32); }}); }
  dynamic size(dynamic l_w, dynamic l_h) { (this.painted = ''); }
  dynamic leave() { this.p.drop('sea'); }
  dynamic path(dynamic l_lay, [dynamic l_dx, dynamic l_dy]) { l_dx ??= 0; l_dy ??= 0; this.p.begin();
{ dynamic l_g = 0;
while ((l_g < l_lay.length)) { dynamic l_c = hxGet(l_lay, l_g);
(l_g = l_g + 1);
this.p.to((hxGet(l_c, 0) + l_dx), (hxGet(l_c, 1) + l_dy));
dynamic l_i = 2;
while ((l_i < l_c.length)) { this.p.line((hxGet(l_c, l_i) + l_dx), (hxGet(l_c, (l_i + 1)) + l_dy));
(l_i = (l_i + 2)); }
this.p.close(); } } }
  dynamic glowC(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_c) { this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, l_x, l_y, l_r, 0, <dynamic>[l_c, (l_c & 16777215)], <dynamic>[0, 1], false); }
  dynamic piece(dynamic l_i, dynamic l_x, dynamic l_y, dynamic l_s, [dynamic l_turn, dynamic l_flip, dynamic l_al]) { l_turn ??= 0; l_flip ??= false; l_al ??= 1; this.p.save();
this.p.move(l_x, l_y);
if ((l_turn != 0)) { this.p.turn(l_turn); }
if ((l_flip == true)) { this.p.scale((-1), 1); }
if ((l_al < 1)) { this.p.alpha(l_al); }
this.p.img('sea-pieces.png', (hxMod(l_i, 6) * 128), (hxInt((l_i / 6)) * 128), 128, 128, ((-l_s) / 2), ((-l_s) / 2), l_s, l_s);
this.p.restore(); }
  dynamic paint() { dynamic l_gthis = this;
dynamic l_ky = hxAdd(hxAdd(hxAdd(hxAdd(this.n, ':'), hxInt(this.a.w)), 'x'), hxInt(this.a.h));
if ((this.painted == l_ky)) { return null; }
(this.painted = l_ky);
(this.sc = kg_U.max((kg_U.min(this.a.w, this.a.h) / hxField(this.L, 'view')), kg_U.max((this.a.w / kg_Sail.SW), (this.a.h / kg_Sail.SH))));
dynamic l_x0 = 1e9;
dynamic l_y0 = 1e9;
dynamic l_x1 = -1e9;
dynamic l_y1 = -1e9;
{ dynamic l_g = 0;
dynamic l_g__1 = HxArr.concat(hxField(this.L, 'way'), <dynamic>[hxField(this.L, 'a'), hxField(this.L, 'b')]);
while ((l_g < l_g__1.length)) { dynamic l_w = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_x0 = kg_U.min(l_x0, hxField(l_w, 'x')));
(l_x1 = kg_U.max(l_x1, hxField(l_w, 'x')));
(l_y0 = kg_U.min(l_y0, hxField(l_w, 'y')));
(l_y1 = kg_U.max(l_y1, hxField(l_w, 'y'))); } }
dynamic l_mw = ((this.a.w / this.sc) * 0.6);
dynamic l_mh = ((this.a.h / this.sc) * 0.6);
(l_x0 = kg_U.max(0, (l_x0 - l_mw)));
(l_y0 = kg_U.max(0, (l_y0 - l_mh)));
(l_x1 = kg_U.min(kg_Sail.SW, (l_x1 + l_mw)));
(l_y1 = kg_U.min(kg_Sail.SH, (l_y1 + l_mh)));
(this.reg = <String, dynamic>{'x': l_x0, 'y': l_y0, 'w': (l_x1 - l_x0), 'h': (l_y1 - l_y0)});
dynamic l_k = kg_U.min(this.sc, (1500 / kg_U.max(hxField(this.reg, 'w'), hxField(this.reg, 'h'))));
dynamic l_r = kg_U.rng(5);
this.p.drop('sea');
this.p.layer('sea', HxMath.ceil((hxField(this.reg, 'w') * l_k)), HxMath.ceil((hxField(this.reg, 'h') * l_k)));
this.p.scale(l_k, l_k);
this.p.move((-l_x0), (-l_y0));
this.p.begin();
this.p.round(l_x0, l_y0, hxField(this.reg, 'w'), hxField(this.reg, 'h'), 0);
this.p.grad(false, 0, l_y0, 0, l_y1, <dynamic>[(-13660241), (-14849390)], <dynamic>[0, 1], false);
{ dynamic l_g__2 = 0;
while ((l_g__2 < 90)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
this.glowC((l_x0 + (l_r() * hxField(this.reg, 'w'))), (l_y0 + (l_r() * hxField(this.reg, 'h'))), (30 + (l_r() * 70)), ((hxMod(l_i, 2) == 1) ? 856439388 : 560908502)); } }
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
dynamic l_g__5 = kg_Sail.coasts;
while ((l_g__4 < l_g__5.length)) { dynamic l_v = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_ax = 1e9;
dynamic l_bx = -1e9;
dynamic l_ay = 1e9;
dynamic l_by = -1e9;
dynamic l_i__1 = 0;
while ((l_i__1 < l_v.length)) { (l_ax = kg_U.min(l_ax, hxGet(l_v, l_i__1)));
(l_bx = kg_U.max(l_bx, hxGet(l_v, l_i__1)));
(l_ay = kg_U.min(l_ay, hxGet(l_v, (l_i__1 + 1))));
(l_by = kg_U.max(l_by, hxGet(l_v, (l_i__1 + 1))));
(l_i__1 = (l_i__1 + 2)); }
if (((((l_ax < (l_x1 + 30)) && (l_bx > (l_x0 - 30))) && (l_ay < (l_y1 + 30))) && (l_by > (l_y0 - 30)))) { HxArr.push(l_g__3, l_v); } } }
dynamic l_near = l_g__3;
this.path(l_near, null, null);
{ { dynamic l_w_0 = 34.0;
dynamic l_w_1 = 0.13;
this.p.stroke(kg_U.al(((l_w_0 > 30) ? (-8857896) : ((l_w_0 > 20) ? (-7544098) : ((l_w_0 > 10) ? (-5443868) : (-2688784)))), l_w_1), l_w_0); }
{ dynamic l_w_0__1 = 22.0;
dynamic l_w_1__1 = 0.18;
this.p.stroke(kg_U.al(((l_w_0__1 > 30) ? (-8857896) : ((l_w_0__1 > 20) ? (-7544098) : ((l_w_0__1 > 10) ? (-5443868) : (-2688784)))), l_w_1__1), l_w_0__1); }
{ dynamic l_w_0__2 = 12.0;
dynamic l_w_1__2 = 0.3;
this.p.stroke(kg_U.al(((l_w_0__2 > 30) ? (-8857896) : ((l_w_0__2 > 20) ? (-7544098) : ((l_w_0__2 > 10) ? (-5443868) : (-2688784)))), l_w_1__2), l_w_0__2); }
{ dynamic l_w_0__3 = 5.0;
dynamic l_w_1__3 = 0.5;
this.p.stroke(kg_U.al(((l_w_0__3 > 30) ? (-8857896) : ((l_w_0__3 > 20) ? (-7544098) : ((l_w_0__3 > 10) ? (-5443868) : (-2688784)))), l_w_1__3), l_w_0__3); } }
this.path(l_near, 1.6, 2.6);
this.p.fill(1494233666, true);
this.path(l_near, null, null);
this.p.grad(false, 0, 150, 0, 1150, <dynamic>[(-4207726), (-2239588), (-1388648)], <dynamic>[0, 0.55, 1], true);
this.p.save();
this.path(l_near, null, null);
this.p.clip(true);
{ dynamic l_g__6 = 0;
while ((l_g__6 < 900)) { dynamic l_i__2 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_hx2 = (l_x0 + (l_r() * hxField(this.reg, 'w')));
dynamic l_hy = (l_y0 + (l_r() * hxField(this.reg, 'h')));
dynamic l_hr = (6 + (l_r() * 20));
l_r();
this.a.oval(l_hx2, l_hy, l_hr, (l_hr * 0.5), hxGet(<dynamic>[527995478, 620755158, 396393030], hxMod(l_i__2, 3))); } }
this.path(l_near, null, null);
this.p.stroke((-2131236678), 9);
this.p.restore();
this.path(l_near, null, null);
this.p.stroke((-5666219), 1.2);
dynamic l_thin; l_thin = (dynamic l_l, dynamic l_c, dynamic l_w__1) { l_gthis.p.begin();
{ dynamic l_g__7 = 0;
dynamic l_g__8 = l_l.length;
while ((l_g__7 < l_g__8)) { dynamic l_i__3 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_z = kg_Sail.at(hxGet(hxGet(l_l, l_i__3), 0), hxGet(hxGet(l_l, l_i__3), 1));
if ((l_i__3 == 0)) { l_gthis.p.to(hxField(l_z, 'x'), hxField(l_z, 'y')); } else { l_gthis.p.line(hxField(l_z, 'x'), hxField(l_z, 'y')); } } }
l_gthis.p.stroke(l_c, l_w__1); };
l_thin(<dynamic>[<dynamic>[15.625, 38.15], <dynamic>[15.63, 38.18], <dynamic>[15.655, 38.24]], (-5666219), 6.4);
l_thin(<dynamic>[<dynamic>[15.61, 38.1], <dynamic>[15.63, 38.18], <dynamic>[15.66, 38.25], <dynamic>[15.675, 38.29]], (-8599860), 4.4);
{ dynamic l_g__9 = 0;
dynamic l_g__10 = kg_Sail.deco;
while ((l_g__9 < l_g__10.length)) { dynamic l_d = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
if (((((hxField(l_d, 'x') > (l_x0 - 20)) && (hxField(l_d, 'x') < (l_x1 + 20))) && (hxField(l_d, 'y') > (l_y0 - 20))) && (hxField(l_d, 'y') < (l_y1 + 20)))) { { this.a.oval((hxField(l_d, 'x') + 2), (hxField(l_d, 'y') + ((hxField(l_d, 'i') > 0) ? 6 : 9)), ((hxField(l_d, 'i') > 0) ? 7 : 11), ((hxField(l_d, 'i') > 0) ? 2.2 : 3.2), 690500126);
this.piece(hxField(l_d, 'i'), hxField(l_d, 'x'), hxField(l_d, 'y'), ((hxField(l_d, 'i') > 0) ? 18 : 26), null, null, null); } } } }
this.p.layerEnd(); }
  dynamic view(dynamic l_W, dynamic l_H) { dynamic l_gthis = this;
this.paint();
dynamic l_hw = ((l_W / this.sc) / 2);
dynamic l_hh = ((l_H / this.sc) / 2);
dynamic l_ax = kg_U.clamp((hxField(this.q, 'x') + (HxMath.cos(this.head) * 14)), kg_U.min(l_hw, (kg_Sail.SW / 2)), kg_U.max((kg_Sail.SW - l_hw), (kg_Sail.SW / 2)));
dynamic l_ay = kg_U.clamp((hxField(this.q, 'y') + (HxMath.sin(this.head) * 14)), kg_U.min(l_hh, (kg_Sail.SH / 2)), kg_U.max((kg_Sail.SH - l_hh), (kg_Sail.SH / 2)));
if ((this.tm < 0.1)) { { (this.cx = l_ax);
(this.cy = l_ay); } }
(this.cx = (this.cx + ((l_ax - this.cx) * 0.12)));
(this.cy = (this.cy + ((l_ay - this.cy) * 0.12)));
dynamic l_t = this.tm;
this.a.box(0, 0, l_W, l_H, 0, (-14454891));
this.p.save();
this.p.move(((l_W / 2) + ((this.shk > 0) ? ((HxMath.sin((l_t * 70)) * 5) * this.shk) : 0)), ((l_H / 2) + ((this.shk > 0) ? ((HxMath.cos((l_t * 57)) * 5) * this.shk) : 0)));
this.p.scale(this.sc, this.sc);
this.p.move((-this.cx), (-this.cy));
this.p.img('sea', 0, 0, this.p.imgW('sea'), this.p.imgH('sea'), hxField(this.reg, 'x'), hxField(this.reg, 'y'), hxField(this.reg, 'w'), hxField(this.reg, 'h'));
dynamic l_wd = this.wind();
dynamic l_cell = 26.0;
dynamic l_ux = HxMath.cos(l_wd);
dynamic l_uy = HxMath.sin(l_wd);
dynamic l_rough = (((hxField(this.L, 'storm') == true) && (this.calm <= 0)) ? 1.0 : 0.0);
{ dynamic l_g = HxMath.floor((((this.cx - l_hw) - 20) / l_cell));
dynamic l_g__1 = HxMath.ceil((((this.cx + l_hw) + 20) / l_cell));
while ((l_g < l_g__1)) { dynamic l_gx = hxPost(l_g, l_g = l_g + 1);
{ dynamic l_g__2 = HxMath.floor((((this.cy - l_hh) - 20) / l_cell));
dynamic l_g__3 = HxMath.ceil((((this.cy + l_hh) + 20) / l_cell));
while ((l_g__2 < l_g__3)) { dynamic l_gy = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_h = ((((l_gx * 7385) ^ (l_gy * 1934)) ^ ((l_gx * l_gy) * 31)) & 1023);
dynamic l_ph = hxMod(((l_t * (0.3 + (l_rough * 0.25))) + (l_h / 1023)), 1);
dynamic l_x = (((l_gx + (hxMod(l_h, 31) / 31)) * l_cell) + ((l_ux * l_ph) * 22));
dynamic l_y = (((l_gy + (hxMod(l_h, 17) / 17)) * l_cell) + ((l_uy * l_ph) * 22));
if (((kg_Sail.land(l_x, l_y) == true) || (kg_Sail.land((l_x + (l_ux * 6)), (l_y + (l_uy * 6))) == true))) { continue; }
dynamic l_o = HxMath.sin((l_ph * 3.141592653589793));
dynamic l_z = ((5 + hxMod(l_h, 5)) + (l_rough * 4));
this.p.begin();
this.p.to((l_x - ((l_uy * l_z) * 0.5)), (l_y + ((l_ux * l_z) * 0.5)));
this.p.quad((l_x + (l_ux * 2.6)), (l_y + (l_uy * 2.6)), (l_x + ((l_uy * l_z) * 0.5)), (l_y - ((l_ux * l_z) * 0.5)));
this.p.stroke(kg_U.al((-1), (((0.16 + (0.4 * (hxMod(l_h, 7) / 7))) + (l_rough * 0.15)) * l_o)), (0.9 + (l_rough * 0.5)));
if ((((l_rough == 0) && (hxMod(l_h, 9) == 0)) && (l_o > 0.75))) { this.a.disc(l_x, l_y, 0.9, kg_U.al((-1322), ((l_o - 0.75) * 3))); } } } } }
dynamic l_big = (hxField(this.L, 'view') * 0.125);
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.foam;
while ((l_g__4 < l_g__5.length)) { dynamic l_f = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((hxField(l_f, 'box') == true)) { this.piece(11, hxField(l_f, 'x'), (hxField(l_f, 'y') + HxMath.sin(((l_t * 3) + hxField(l_f, 'x')))), (l_big * 0.32), (HxMath.sin((l_t + hxField(l_f, 'x'))) * 0.3), false, (1 - (hxField(l_f, 't') / hxField(l_f, 'l')))); } else { this.a.disc(hxField(l_f, 'x'), hxField(l_f, 'y'), (0.8 + ((2.4 * hxField(l_f, 't')) / hxField(l_f, 'l'))), kg_U.al((-1), (0.5 * (1 - (hxField(l_f, 't') / hxField(l_f, 'l')))))); } } }
{ { dynamic l_o__1 = hxField(this.L, 'a');
this.piece(10, hxField(l_o__1, 'x'), (hxField(l_o__1, 'y') - (l_big * 0.3)), (l_big * 0.9), null, null, null);
this.a.halo(this.a.T(hxField(this.L, 'out'), null), hxField(l_o__1, 'x'), ((hxField(l_o__1, 'y') + 7) + (12 / this.sc)), (15 / this.sc), (-1), (-1089592784), (4 / this.sc), null); }
{ dynamic l_o__2 = hxField(this.L, 'b');
{ dynamic l_r = (l_t * hxMod(0.6, 1));
this.a.ring(hxField(l_o__2, 'x'), hxField(l_o__2, 'y'), (8 + (12 * l_r)), kg_U.al((-868018), (1 - l_r)), 1.6); }
this.piece(10, hxField(l_o__2, 'x'), (hxField(l_o__2, 'y') - (l_big * 0.3)), (l_big * 0.9), null, null, null);
this.a.halo(this.a.T(hxField(this.L, 'to'), null), hxField(l_o__2, 'x'), ((hxField(l_o__2, 'y') + 7) + (12 / this.sc)), (15 / this.sc), (-1), (-1089592784), (4 / this.sc), null); } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = hxField(this.L, 'food').length;
while ((l_g__6 < l_g__7)) { dynamic l_i = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
if (!(hxGet(this.eaten, l_i) == true)) { { dynamic l_f__1 = hxGet(hxField(this.L, 'food'), l_i);
this.glowC(hxField(l_f__1, 'x'), hxField(l_f__1, 'y'), (l_big * 0.46), (-1275073366));
this.piece(7, hxField(l_f__1, 'x'), (hxField(l_f__1, 'y') + (HxMath.sin(((l_t * 2) + l_i)) * 1.2)), (l_big * 0.52), null, null, null); } } } }
if (!(this.letter == true)) { { dynamic l_yy = (hxField(this.scroll, 'y') + (HxMath.sin((l_t * 2.1)) * 1.2));
dynamic l_z2 = (l_big * 0.15);
this.glowC(hxField(this.scroll, 'x'), l_yy, (l_big * 0.5), (-1275073366));
this.p.save();
this.p.move(hxField(this.scroll, 'x'), l_yy);
this.p.turn((-.35 + (HxMath.sin(l_t) * 0.08)));
this.a.box(((-l_z2) * 1.3), ((-l_z2) * 0.8), (l_z2 * 2.6), (l_z2 * 1.6), 0, (-529205));
this.a.edge(((-l_z2) * 1.3), ((-l_z2) * 0.8), (l_z2 * 2.6), (l_z2 * 1.6), 0, (-7706058), 0.8);
{ { dynamic l_k = (-1);
this.p.begin();
this.p.arc(((l_k * l_z2) * 1.35), 0, (l_z2 * 0.3), (l_z2 * 1.05), 0, 6.283185307179586);
this.p.fill((-2507132), false);
this.p.begin();
this.p.arc(((l_k * l_z2) * 1.35), 0, (l_z2 * 0.3), (l_z2 * 1.05), 0, 6.283185307179586);
this.p.stroke((-7706058), 0.8); }
{ dynamic l_k__1 = 1;
this.p.begin();
this.p.arc(((l_k__1 * l_z2) * 1.35), 0, (l_z2 * 0.3), (l_z2 * 1.05), 0, 6.283185307179586);
this.p.fill((-2507132), false);
this.p.begin();
this.p.arc(((l_k__1 * l_z2) * 1.35), 0, (l_z2 * 0.3), (l_z2 * 1.05), 0, 6.283185307179586);
this.p.stroke((-7706058), 0.8); } }
{ this.a.seg(((-l_z2) * 0.85), (((-1) * l_z2) * 0.4), (l_z2 * 0.85), (((-1) * l_z2) * 0.4), (-1722138594), 0.5);
this.a.seg(((-l_z2) * 0.85), ((0 * l_z2) * 0.4), (l_z2 * 0.85), ((0 * l_z2) * 0.4), (-1722138594), 0.5);
this.a.seg(((-l_z2) * 0.85), (l_z2 * 0.4), (l_z2 * 0.85), (l_z2 * 0.4), (-1722138594), 0.5); }
this.a.disc(0, (l_z2 * 0.75), (l_z2 * 0.28), (-5031892));
this.p.restore(); } }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = this.dolphins.length;
while ((l_g__8 < l_g__9)) { dynamic l_i__1 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
dynamic l_d = hxGet(this.dolphins, l_i__1);
dynamic l_o__3 = ((l_t * 1.1) + (l_i__1 * 2));
dynamic l_u = HxMath.sin(l_o__3);
if ((l_u > -.15)) { this.piece(8, (hxField(l_d, 'x') + (HxMath.cos(l_o__3) * (-11))), (hxField(l_d, 'y') - (l_u * 6)), (l_big * 0.6), (HxMath.cos(l_o__3) * -.5), false, kg_U.clamp(((l_u * 4) + 0.6), 0, 1)); } } }
dynamic l_bk = (kg_U.hyp(hxField(this.v, 'x'), hxField(this.v, 'y')) / hxField(this.L, 'speed'));
dynamic l_dr = (HxMath.atan2(hxField(this.v, 'y'), hxField(this.v, 'x')) + 3.141592653589793);
if ((l_bk > 0.12)) { { dynamic l_bx = HxMath.cos(l_dr);
dynamic l_by = HxMath.sin(l_dr);
{ { dynamic l_m = (-1);
this.p.begin();
this.p.to(((hxField(this.q, 'x') + (l_bx * 3)) - ((l_by * 2) * l_m)), (((hxField(this.q, 'y') + 3) + (l_by * 3)) + ((l_bx * 2) * l_m)));
this.p.quad(((hxField(this.q, 'x') + (l_bx * 13)) - ((l_by * 3) * l_m)), (((hxField(this.q, 'y') + 3) + (l_by * 13)) + ((l_bx * 3) * l_m)), (hxField(this.q, 'x') + (((l_bx * 28) - ((l_by * 9) * l_m)) * l_bk)), ((hxField(this.q, 'y') + 3) + (((l_by * 28) + ((l_bx * 9) * l_m)) * l_bk)));
this.p.stroke(kg_U.al((-1), (0.55 * kg_U.min(1, l_bk))), 1.7); }
{ dynamic l_m__1 = 1;
this.p.begin();
this.p.to(((hxField(this.q, 'x') + (l_bx * 3)) - ((l_by * 2) * l_m__1)), (((hxField(this.q, 'y') + 3) + (l_by * 3)) + ((l_bx * 2) * l_m__1)));
this.p.quad(((hxField(this.q, 'x') + (l_bx * 13)) - ((l_by * 3) * l_m__1)), (((hxField(this.q, 'y') + 3) + (l_by * 13)) + ((l_bx * 3) * l_m__1)), (hxField(this.q, 'x') + (((l_bx * 28) - ((l_by * 9) * l_m__1)) * l_bk)), ((hxField(this.q, 'y') + 3) + (((l_by * 28) + ((l_bx * 9) * l_m__1)) * l_bk)));
this.p.stroke(kg_U.al((-1), (0.55 * kg_U.min(1, l_bk))), 1.7); } } } }
this.a.oval((hxField(this.q, 'x') + 1.5), (hxField(this.q, 'y') + (l_big * 0.32)), (l_big * 0.42), (l_big * 0.12), 1292511292);
dynamic l_rg = (((hxField(this.L, 'storm') == true) || (this.inCloud() == true)) ? 2.4 : 1);
if (!((this.safe > 0) && (hxMod(HxMath.floor((l_t * 9)), 2) == 1))) { this.piece(6, hxField(this.q, 'x'), ((hxField(this.q, 'y') + ((HxMath.sin((l_t * 2.3)) * 0.7) * l_rg)) - (l_big * 0.1)), l_big, (this.lean + ((HxMath.sin((l_t * 1.7)) * 0.035) * l_rg)), this.left, null); }
if ((this.boost > 0)) { { dynamic l_g__10 = 0;
while ((l_g__10 < 6)) { dynamic l_i__2 = hxPost(l_g__10, l_g__10 = l_g__10 + 1);
dynamic l_k__2 = hxMod(((l_t * 1.8) + (l_i__2 / 6)), 1);
dynamic l_ox = (((-HxMath.sin(this.head)) * (l_i__2 - 2.5)) * 5);
dynamic l_oy = ((HxMath.cos(this.head) * (l_i__2 - 2.5)) * 5);
this.a.seg(((hxField(this.q, 'x') + l_ox) + (HxMath.cos(this.head) * (18 - (40 * l_k__2)))), ((hxField(this.q, 'y') + l_oy) + (HxMath.sin(this.head) * (18 - (40 * l_k__2)))), ((hxField(this.q, 'x') + l_ox) + (HxMath.cos(this.head) * (11 - (40 * l_k__2)))), ((hxField(this.q, 'y') + l_oy) + (HxMath.sin(this.head) * (11 - (40 * l_k__2)))), (-1711276033), 0.9); } } }
{ dynamic l_g__11 = 0;
dynamic l_g__12 = this.clouds;
while ((l_g__11 < l_g__12.length)) { dynamic l_c = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
dynamic l_o__4 = this.cl(l_c);
dynamic l_k__3 = ((this.calm > 0) ? 0.35 : 0.92);
this.a.oval((hxField(l_o__4, 'x') + 4), (hxField(l_o__4, 'y') + 12), hxField(l_c, 's'), (hxField(l_c, 's') * 0.55), kg_U.al((-15721940), (0.22 * l_k__3)));
this.piece(9, hxField(l_o__4, 'x'), hxField(l_o__4, 'y'), (hxField(l_c, 's') * 2.5), 0, false, l_k__3); } }
{ dynamic l_g__13 = 0;
dynamic l_g__14 = this.gulls;
while ((l_g__13 < l_g__14.length)) { dynamic l_u__1 = hxGet(l_g__14, l_g__13);
(l_g__13 = l_g__13 + 1);
dynamic l_f__2 = (HxMath.sin(((l_t * 7) + hxField(l_u__1, 'y'))) * 2.2);
this.p.begin();
this.p.to((hxField(l_u__1, 'x') - 5), (hxField(l_u__1, 'y') - l_f__2));
this.p.quad((hxField(l_u__1, 'x') - 2), (hxField(l_u__1, 'y') - 2), hxField(l_u__1, 'x'), hxField(l_u__1, 'y'));
this.p.quad((hxField(l_u__1, 'x') + 2), (hxField(l_u__1, 'y') - 2), (hxField(l_u__1, 'x') + 5), (hxField(l_u__1, 'y') - l_f__2));
this.p.stroke((-1), 1.3); } }
this.p.restore();
if (((this.tint == 'dawn') || (this.tint == 'dusk'))) { { this.p.begin();
this.p.round(0, 0, l_W, l_H, 0);
this.p.grad(false, 0, 0, l_W, l_H, ((this.tint == 'dawn') ? <dynamic>[1124058232, 343439560] : <dynamic>[1040157776, 1028663406]), <dynamic>[0, 1], false); } }
dynamic l_ex = (((hxField(this.q, 'x') - this.cx) * this.sc) + (l_W / 2));
dynamic l_ey = (((hxField(this.q, 'y') - this.cy) * this.sc) + (l_H / 2));
if ((hxField(this.L, 'storm') == true)) { { dynamic l_li = ((this.flash() == true) ? (1 - (hxMod(l_t, 5) / 1.7)) : 0);
dynamic l_sm = ((this.calm > 0) ? 0.5 : 1);
this.p.begin();
this.p.round(0, 0, l_W, l_H, 0);
this.p.grad(true, l_ex, l_ey, (kg_U.min(l_W, l_H) * 0.8), 0, <dynamic>[kg_U.al((-16117720), ((0.28 * (1 - l_li)) * l_sm)), kg_U.al((-16249824), ((0.84 * (1 - (l_li * 0.8))) * l_sm))], <dynamic>[0, 1], false);
if ((hxMod(l_t, 5) < 0.12)) { this.a.box(0, 0, l_W, l_H, 0, (-2132218113)); }
if ((hxMod(l_t, 5) < 0.28)) { { dynamic l_ba = HxMath.atan2((hxField(hxField(this.L, 'b'), 'y') - hxField(this.q, 'y')), (hxField(hxField(this.L, 'b'), 'x') - hxField(this.q, 'x')));
dynamic l_br = (kg_U.min(l_W, l_H) * 0.46);
dynamic l_zx = kg_U.clamp((l_ex + (HxMath.cos(l_ba) * l_br)), 20, (l_W - 20));
dynamic l_zy = kg_U.clamp((l_ey + (HxMath.sin(l_ba) * l_br)), 80, (l_H - 20));
this.p.begin();
this.p.to((l_zx + 26), (l_zy - 130));
this.p.line((l_zx - 6), (l_zy - 74));
this.p.line((l_zx + 14), (l_zy - 66));
this.p.line(l_zx, l_zy);
this.p.stroke((-724528), 3); } }
if ((this.calm <= 0)) { { this.p.begin();
{ dynamic l_g__15 = 0;
dynamic l_g__16 = this.drops;
while ((l_g__15 < l_g__16.length)) { dynamic l_d__1 = hxGet(l_g__16, l_g__15);
(l_g__15 = l_g__15 + 1);
dynamic l_rx = hxMod((hxMod(((((hxGet(l_d__1, 0) * l_W) * 1.3) - (l_t * 210)) + (hxGet(l_d__1, 1) * 400)), (l_W * 1.2)) + (l_W * 1.2)), (l_W * 1.2));
dynamic l_ry = (hxMod(((hxGet(l_d__1, 1) * l_H) + (l_t * 760)), (l_H + 40)) - 20);
this.p.to(l_rx, l_ry);
this.p.line((l_rx - 10), (l_ry + 24)); } }
this.p.stroke(1557127412, 1.3); } } } }
dynamic l_arrow; l_arrow = (dynamic l_o__5, dynamic l_c__1) { dynamic l_X = (((hxField(l_o__5, 'x') - l_gthis.cx) * l_gthis.sc) + (l_W / 2));
dynamic l_Y = (((hxField(l_o__5, 'y') - l_gthis.cy) * l_gthis.sc) + (l_H / 2));
if (((((l_X > 20) && (l_X < (l_W - 20))) && (l_Y > 50)) && (l_Y < (l_H - 20)))) { return null; }
dynamic l_an = HxMath.atan2((l_Y - l_ey), (l_X - l_ex));
l_gthis.p.save();
l_gthis.p.move((l_ex + (HxMath.cos(l_an) * 78)), (l_ey + (HxMath.sin(l_an) * 78)));
l_gthis.p.turn(l_an);
{ { l_gthis.p.begin();
l_gthis.p.to(18, 0);
l_gthis.p.line((-11), (-13));
l_gthis.p.line((-5), 0);
l_gthis.p.line((-11), 13);
l_gthis.p.close();
l_gthis.p.fill(l_c__1, false); }
{ l_gthis.p.begin();
l_gthis.p.to(18, 0);
l_gthis.p.line((-11), (-13));
l_gthis.p.line((-5), 0);
l_gthis.p.line((-11), 13);
l_gthis.p.close();
l_gthis.p.stroke((-1289217016), 2); } }
l_gthis.p.restore(); };
if (!(this.ended == true)) { { if ((!(hxField(this.L, 'storm') == true) || (this.flash() == true))) { l_arrow(hxField(this.L, 'b'), (-868018)); }
if ((this.see > 0)) { { { dynamic l_g__17 = 0;
dynamic l_g__18 = hxField(this.L, 'food').length;
while ((l_g__17 < l_g__18)) { dynamic l_i__3 = hxPost(l_g__17, l_g__17 = l_g__17 + 1);
if (!(hxGet(this.eaten, l_i__3) == true)) { l_arrow(hxGet(hxField(this.L, 'food'), l_i__3), (-3132)); } } }
if (!(this.letter == true)) { l_arrow(this.scroll, (-1471893)); } } } } }
dynamic l_hy = (this.a.top + 32);
dynamic l_wx = ((this.a.rtl == true) ? (l_W - 32) : 32.0);
this.a.disc(l_wx, l_hy, 20, 1460673576);
this.p.save();
this.p.move(l_wx, l_hy);
this.p.turn(l_wd);
this.p.begin();
this.p.to((-11), 0);
this.p.line(11, 0);
this.p.to(5, (-6));
this.p.line(11, 0);
this.p.line(5, 6);
this.p.stroke((-1), 2.6);
this.p.restore();
{ dynamic l_g__19 = 0;
while ((l_g__19 < 7)) { dynamic l_i__4 = hxPost(l_g__19, l_g__19 = l_g__19 + 1);
this.p.save();
this.p.alpha(((((l_i__4 < 3) ? (l_i__4 < this.hull) : ((l_i__4 < 6) ? ((l_i__4 - 3) < this.count) : this.letter)) == true) ? 0.95 : 0.22));
this.a.txt(((l_i__4 < 3) ? '❤️' : ((l_i__4 < 6) ? '🍞' : '📜')), ((this.a.rtl == true) ? ((l_W - 66) - (l_i__4 * 22)) : (66 + (l_i__4 * 22))), l_hy, 16, (-1), null, null, null);
this.p.restore(); } } }
  void nw_kg_Sail(dynamic l_a) { nw_kg_Stage(l_a); }
}
class kg_Tower extends kg_Stage {
  static dynamic SH = HxStringMap();
  static dynamic SIZE = <dynamic>[33.0, 46, 62, 34];
  static dynamic SPEED = <dynamic>[25.0, 35, 31, 23];
  static dynamic LOOK = <dynamic>[<dynamic>['c172', 'pc12', 'pa34', 'be20'], <dynamic>['a320', 'b738', 'e190', 'a321'], <dynamic>['a359', 'b77w', 'b789', 'a380'], <dynamic>['ec35', 'h225']];
  static dynamic LIV = <dynamic>[(-14721112), (-5031892), (-14779828), (-2517461), (-14402731), (-13923175)];
  static dynamic F(dynamic l_id, dynamic l_name, dynamic l_ground, dynamic l_strips, dynamic l_term, dynamic l_goal, dynamic l_slow, dynamic l_fast, dynamic l_mix, dynamic l_o) { return <String, dynamic>{'id': l_id, 'name': l_name, 'ground': l_ground, 'strips': l_strips, 'term': l_term, 'goal': l_goal, 'slow': l_slow, 'fast': l_fast, 'mix': l_mix, 'medic': hxGet(l_o, 0), 'leave': hxGet(l_o, 1), 'wind': hxGet(l_o, 2), 'rain': hxGet(l_o, 3), 'night': hxGet(l_o, 4), 'aurora': hxGet(l_o, 5), 'storms': hxGet(l_o, 6)}; }
  static dynamic FIELDS = <dynamic>[kg_Tower.F('BEY', 'Beirut', 'sea', <dynamic>[<dynamic>[150, 520, 250, 260]], <dynamic>[282, 360, 40, 130], 6, 11, 7, <dynamic>[0, 1, 0, 0], <dynamic>[0, 0, 0, 0, 0, 0, 0]), kg_Tower.F('ATH', 'Athens', 'green', <dynamic>[<dynamic>[125, 540, 125, 250], <dynamic>[305, 520, 305, 360, 1]], <dynamic>[192, 330, 46, 150], 9, 9, 5.5, <dynamic>[2, 3, 0, 0], <dynamic>[1, 0, 0, 0, 0, 0, 0]), kg_Tower.F('CAI', 'Cairo', 'desert', <dynamic>[<dynamic>[90, 330, 330, 270], <dynamic>[90, 470, 330, 530]], <dynamic>[140, 378, 140, 42], 12, 9, 5.4, <dynamic>[0, 3, 2, 0], <dynamic>[1, 3, 0, 0, 0, 0, 0]), kg_Tower.F('YUL', 'Montreal', 'snow', <dynamic>[<dynamic>[110, 560, 230, 260], <dynamic>[310, 520, 345, 380, 1]], <dynamic>[232, 420, 44, 130], 13, 9, 5.2, <dynamic>[3, 3, 1, 0], <dynamic>[1, 3, 1, 0, 0, 0, 0]), kg_Tower.F('SYD', 'Sydney', 'sea', <dynamic>[<dynamic>[190, 540, 160, 250], <dynamic>[325, 250]], <dynamic>[240, 350, 44, 140], 14, 8.4, 5, <dynamic>[0, 3, 1, 2], <dynamic>[1, 3, 0, 0, 0, 0, 0]), kg_Tower.F('LHR', 'London', 'green', <dynamic>[<dynamic>[75, 290, 345, 290], <dynamic>[345, 500, 75, 500]], <dynamic>[120, 372, 180, 46], 18, 7.4, 4.3, <dynamic>[0, 4, 3, 0], <dynamic>[2, 5, 1, 1, 0, 0, 0]), kg_Tower.F('KEF', 'Reykjavik', 'snow', <dynamic>[<dynamic>[130, 540, 130, 260], <dynamic>[300, 330, 345, 480, 1], <dynamic>[300, 590]], <dynamic>[196, 350, 44, 130], 18, 7.4, 4.4, <dynamic>[3, 3, 1, 2], <dynamic>[2, 4, 0, 0, 1, 1, 0]), kg_Tower.F('JFK', 'New York', 'sea', <dynamic>[<dynamic>[80, 300, 330, 240], <dynamic>[330, 560, 90, 510], <dynamic>[345, 400]], <dynamic>[130, 372, 150, 48], 22, 7, 4, <dynamic>[0, 4, 3, 2], <dynamic>[2, 5, 1, 0, 1, 0, 2])];
  static dynamic HINT = <dynamic>['Touch a plane and draw its way to one end of the runway.', 'Small planes may use the short runway. Large ones need the long one.', 'A plane at the runway wants to leave. Tap it when the runway is free.', 'The wind blows. Land only at the end with the green arrows.', 'Helicopters land on the round H.', 'Two planes must never come too close.', 'Night shift: watch the lights.', 'Planes lose their way in the storm clouds. Lead them around.'];
  static dynamic dist(dynamic l_a, dynamic l_b) { return kg_U.hyp((hxField(l_a, 'x') - hxField(l_b, 'x')), (hxField(l_a, 'y') - hxField(l_b, 'y'))); }
  static dynamic pd(dynamic l_m, dynamic l_q) { return kg_U.hyp((l_m.x - hxField(l_q, 'x')), (l_m.y - hxField(l_q, 'y'))); }
  static dynamic turn(dynamic l_from, dynamic l_to, dynamic l_most) { dynamic l_d = hxMod((l_to - l_from), 6.283185307179586);
if ((l_d > 3.141592653589793)) { (l_d = (l_d - 6.283185307179586)); }
if ((l_d < -3.14159265358979312)) { (l_d = (l_d + 6.283185307179586)); }
return (l_from + kg_U.clamp(l_d, (-l_most), l_most)); }
  dynamic D;
  dynamic n = 0;
  dynamic endless = false;
  dynamic f;
  dynamic S = <dynamic>[];
  dynamic T;
  dynamic V;
  dynamic sc = 1.0;
  dynamic wide = false;
  dynamic painted = '';
  dynamic planes = <dynamic>[];
  dynamic coming = <dynamic>[];
  dynamic puffs = <dynamic>[];
  dynamic storms = <dynamic>[];
  dynamic near;
  dynamic clouds = <dynamic>[];
  dynamic cars = <dynamic>[];
  dynamic glints = <dynamic>[];
  dynamic late_ = <dynamic>[];
  dynamic coast = <dynamic>[];
  dynamic tm = 0.0;
  dynamic next = 1.0;
  dynamic landed = 0;
  dynamic left = 0;
  dynamic scares = 0;
  dynamic met = null;
  dynamic streak = 0;
  dynamic wind = 0;
  dynamic windT = 0.0;
  dynamic turned = false;
  dynamic medics = 0;
  dynamic sent = 0;
  dynamic shk = 0.0;
  dynamic held = null;
  dynamic ended = false;
  dynamic ids = 1;
  dynamic fastX = 1;
  dynamic takes(dynamic l_s, dynamic l_k) { if ((hxField(l_s, 'pad') == true)) { return (l_k == 3); } else { if ((l_k != 3)) { { if ((hxField(l_s, 'small') == true)) { return (l_k == 0); } else { return true; } } } else { return false; } } }
  dynamic R() { return HxMath.random(); }
  dynamic shape(dynamic l_nm) { if ((kg_Tower.SH.exists(l_nm) == true)) { return kg_Tower.SH.get(l_nm); }
dynamic l_l = HxReflect.field(this.a.json('planes'), l_nm);
dynamic l_s = <String, dynamic>{'l': l_l, 'x0': 1e9, 'x1': -1e9, 'y0': 1e9, 'y1': -1e9, 'w': 0, 'h': 0, 'big': 0, 'cx': 0};
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
dynamic l_i = 0;
while ((l_i < l_q.length)) { (hxPut(l_s, 'x0', kg_U.min(hxField(l_s, 'x0'), hxGet(l_q, l_i))));
(hxPut(l_s, 'x1', kg_U.max(hxField(l_s, 'x1'), hxGet(l_q, l_i))));
(hxPut(l_s, 'y0', kg_U.min(hxField(l_s, 'y0'), hxGet(l_q, (l_i + 1)))));
(hxPut(l_s, 'y1', kg_U.max(hxField(l_s, 'y1'), hxGet(l_q, (l_i + 1)))));
(l_i = (l_i + 2)); } } }
(hxPut(l_s, 'w', (hxField(l_s, 'x1') - hxField(l_s, 'x0'))));
(hxPut(l_s, 'h', (hxField(l_s, 'y1') - hxField(l_s, 'y0'))));
(hxPut(l_s, 'big', kg_U.max(hxField(l_s, 'w'), hxField(l_s, 'h'))));
(hxPut(l_s, 'cx', ((hxField(l_s, 'x0') + hxField(l_s, 'x1')) / 2)));
kg_Tower.SH.set(l_nm, l_s);
return l_s; }
  dynamic start() { (this.a.sayY = 56);
(this.D = this.a.kept('tower'));
if ((this.D == null)) { (this.D = <String, dynamic>{'s': <String, dynamic>{}, 'e': <String, dynamic>{}}); }
(this.hx = <dynamic>[]);
this.goHome(); }
  dynamic st(dynamic l_i) { dynamic l_x = HxReflect.field(hxField(this.D, 's'), hxField(hxGet(kg_Tower.FIELDS, l_i), 'id'));
if ((l_x == null)) { return 0; } else { return l_x; } }
  dynamic rec(dynamic l_i) { dynamic l_x = HxReflect.field(hxField(this.D, 'e'), hxField(hxGet(kg_Tower.FIELDS, l_i), 'id'));
if ((l_x == null)) { return 0; } else { return l_x; } }
  dynamic lead() { dynamic l_all = true;
{ if ((this.st(0) == 0)) { (l_all = false); }
if ((this.st(1) == 0)) { (l_all = false); }
if ((this.st(2) == 0)) { (l_all = false); }
if ((this.st(3) == 0)) { (l_all = false); }
if ((this.st(4) == 0)) { (l_all = false); }
if ((this.st(5) == 0)) { (l_all = false); }
if ((this.st(6) == 0)) { (l_all = false); }
if ((this.st(7) == 0)) { (l_all = false); } }
return hxAdd(this.a.T('Draw the way to the runway for every plane, and keep them apart.', null), ((l_all == true) ? hxAdd('\n', this.a.T('Every sky is safe with you.', null)) : '')); }
  dynamic cells() { dynamic l_gthis = this;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 8)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_k = l_i;
HxArr.push(l_g, <String, dynamic>{'name': this.a.T(hxField(hxGet(kg_Tower.FIELDS, l_i), 'name'), null), 'sub': '', 'stars': this.st(l_i), 'lock': ((l_i > 0) && (this.st((l_i - 1)) == 0)), 'mark': ((this.rec(l_i) > 0) ? hxAdd('∞ ', this.rec(l_i)) : null), 'pic': (dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { l_gthis.thumb(l_k, l_x, l_y, l_w, l_h); }, 'f': () { if ((l_gthis.st(l_k) > 0)) { l_gthis.choose(l_k); } else { l_gthis.shift(l_k, false); } }}); } }
return l_g; }
  dynamic thumb(dynamic l_i, dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_nm = hxAdd('tw', l_i);
if (!(hxGet(this.thumbs, l_i) == true)) { { (hxSet(this.thumbs, l_i, true));
(this.f = hxGet(kg_Tower.FIELDS, l_i));
(this.wide = false);
this.layout();
dynamic l_k = 0.866738894907909;
dynamic l_s = hxGet(this.S, 0);
dynamic l_mx = ((hxField(hxField(hxGet(this.S, 0), 'a'), 'x') * 0.3) + ((hxField(this.T, 'x') + (hxField(this.T, 'w') / 2)) * 0.7));
dynamic l_my = (hxField(this.T, 'y') + (hxField(this.T, 'h') / 2));
(this.V = <String, dynamic>{'x': (l_mx - 184.6), 'y': (l_my - 103.8), 'w': 369.2, 'h': 207.7});
this.p.layer(l_nm, 320, 180);
this.p.scale(l_k, l_k);
this.p.move((-hxField(this.V, 'x')), (-hxField(this.V, 'y')));
this.ground(true);
dynamic l_m = (kg_Plane()..nw_kg_Plane());
(l_m.col = hxMod(l_i, 6));
(l_m.x = (hxField(hxField(l_s, 'a'), 'x') + ((hxField(hxField(l_s, 'b'), 'x') - hxField(hxField(l_s, 'a'), 'x')) * 0.62)));
(l_m.y = (hxField(hxField(l_s, 'a'), 'y') + ((hxField(hxField(l_s, 'b'), 'y') - hxField(hxField(l_s, 'a'), 'y')) * 0.62)));
(l_m.nose = hxField(l_s, 'dir'));
(l_m.high = 0.3);
(l_m.age = 0.5);
this.plane(l_m, (hxField(this.f, 'night') > 0));
this.p.layerEnd();
(this.painted = ''); } }
this.p.img(l_nm, 0, 0, this.p.imgW(l_nm), this.p.imgH(l_nm), l_x, l_y, l_w, l_h); }
  dynamic thumbs = (() { { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false); }
return l_g; } })();
  dynamic leave() { this.p.drop('tower');
{ this.p.drop(hxAdd('tw', 0));
this.p.drop(hxAdd('tw', 1));
this.p.drop(hxAdd('tw', 2));
this.p.drop(hxAdd('tw', 3));
this.p.drop(hxAdd('tw', 4));
this.p.drop(hxAdd('tw', 5));
this.p.drop(hxAdd('tw', 6));
this.p.drop(hxAdd('tw', 7)); }
dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false);
HxArr.push(l_g, false); }
(this.thumbs = l_g); }
  dynamic choose(dynamic l_i) { dynamic l_gthis = this;
this.a.show('✈️', this.a.T(hxField(hxGet(kg_Tower.FIELDS, l_i), 'name'), null), hxAdd(this.a.T('Endless sky: how many can you bring home?', null), ((this.rec(l_i) > 0) ? hxAdd(' ', this.a.T('Your record: {0}', <dynamic>[this.rec(l_i)])) : '')), <dynamic>[<String, dynamic>{'t': hxAdd('✈️ ', this.a.T('A shift of {0} planes', <dynamic>[hxField(hxGet(kg_Tower.FIELDS, l_i), 'goal')])), 'f': () { l_gthis.shift(l_i, false); }, 'main': true}, <String, dynamic>{'t': hxAdd('∞ ', this.a.T('Endless sky', null)), 'f': () { l_gthis.shift(l_i, true); }, 'main': true}, <String, dynamic>{'t': this.a.T('Back', null), 'f': this.a.shut, 'main': false}], this.a.shut, null); }
  dynamic shift(dynamic l_i, dynamic l_e) { this.a.shut();
(this.n = l_i);
(this.endless = l_e);
(this.f = hxGet(kg_Tower.FIELDS, l_i));
(this.home = false);
(this.run = true);
(this.ended = false);
(this.over = false);
(this.painted = '');
(this.fastX = 1);
this.view0();
(this.planes = <dynamic>[]);
(this.coming = <dynamic>[]);
(this.puffs = <dynamic>[]);
(this.storms = <dynamic>[]);
(this.near = HxStringMap());
(this.tm = 0);
(this.next = 1);
(this.landed = (this.left = (this.scares = (this.streak = 0))));
(this.met = null);
(this.wind = 0);
(this.windT = 0);
(this.turned = false);
(this.medics = 0);
(this.sent = 0);
(this.held = null);
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.f, 'storms');
while ((l_g < l_g__1)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
HxArr.push(this.storms, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * (0.2 + (0.6 * this.R())))), 'y': (hxField(this.V, 'y') + ((hxField(this.V, 'h') * (l_k + 0.3)) / hxField(this.f, 'storms')))}); } }
this.a.say(this.a.T(hxGet(kg_Tower.HINT, this.n), null), 8); }
  dynamic help() { return this.a.T('Land every plane, and keep them apart.', null); }
  dynamic info() { if ((this.home == true)) { return ''; } else { return hxAdd(hxAdd(hxAdd(this.a.T(hxField(this.f, 'name'), null), ' · '), ((this.endless == true) ? hxAdd(this.a.T('Endless sky', null), ' · ') : '')), this.a.T('{0} of {1} are safe', <dynamic>[this.landed, ((this.endless == true) ? '∞' : hxAdd('', hxField(this.f, 'goal')))])); } }
  dynamic menu() { dynamic l_gthis = this;
if ((this.home == true)) { return <dynamic>[]; }
dynamic l_l = <dynamic>[<String, dynamic>{'t': hxAdd(hxAdd('⏩ ', this.a.T('Faster', null)), ((this.fastX == 2) ? ' ✓' : '')), 'f': () { (l_gthis.fastX = (3 - l_gthis.fastX));
l_gthis.a.shut(); }}, <String, dynamic>{'t': hxAdd('↻ ', this.a.T('Start again', null)), 'f': () { l_gthis.shift(l_gthis.n, l_gthis.endless); }}, <String, dynamic>{'t': hxAdd('🗼 ', this.a.T('All airports', null)), 'f': this.goHome}];
return l_l; }
  dynamic strip(dynamic l_s) { dynamic l_pad = (l_s.length < 4);
dynamic l_A = <String, dynamic>{'x': hxGet(l_s, 0), 'y': hxGet(l_s, 1)};
dynamic l_B = ((l_pad == true) ? l_A : <String, dynamic>{'x': hxGet(l_s, 2), 'y': hxGet(l_s, 3)});
return <String, dynamic>{'a': l_A, 'b': l_B, 'pad': l_pad, 'small': (l_s.length > 4), 'len': kg_Tower.dist(l_A, l_B), 'dir': HxMath.atan2((hxField(l_B, 'y') - hxField(l_A, 'y')), (hxField(l_B, 'x') - hxField(l_A, 'x')))}; }
  dynamic layout() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.f, 'strips');
while ((l_g__1 < l_g__2.length)) { dynamic l_s = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, this.strip((!(this.wide == true) ? l_s : ((l_s.length < 4) ? <dynamic>[hxGet(l_s, 1), hxGet(l_s, 0)] : ((l_s.length > 4) ? <dynamic>[hxGet(l_s, 1), hxGet(l_s, 0), hxGet(l_s, 3), hxGet(l_s, 2), 1] : <dynamic>[hxGet(l_s, 1), hxGet(l_s, 0), hxGet(l_s, 3), hxGet(l_s, 2)]))))); } }
(this.S = l_g);
dynamic l_t = hxField(this.f, 'term');
(this.T = ((this.wide == true) ? <String, dynamic>{'x': hxGet(l_t, 1), 'y': hxGet(l_t, 0), 'w': hxGet(l_t, 3), 'h': hxGet(l_t, 2)} : <String, dynamic>{'x': hxGet(l_t, 0), 'y': hxGet(l_t, 1), 'w': hxGet(l_t, 2), 'h': hxGet(l_t, 3)})); }
  dynamic view0() { dynamic l_w = this.a.w;
dynamic l_h = this.a.h;
dynamic l_wd = (l_w > l_h);
if ((((l_wd != this.wide) && (this.planes.length > 0)) && !(this.home == true))) { { (this.planes = <dynamic>[]);
(this.coming = <dynamic>[]);
(this.held = null); } }
(this.wide = l_wd);
dynamic l_W = ((this.wide == true) ? 780.0 : 420.0);
dynamic l_H = ((this.wide == true) ? 420.0 : 780.0);
(this.sc = kg_U.min((l_w / l_W), (l_h / l_H)));
(this.V = <String, dynamic>{'x': ((l_W / 2) - ((l_w / this.sc) / 2)), 'y': ((l_H / 2) - ((l_h / this.sc) / 2)), 'w': (l_w / this.sc), 'h': (l_h / this.sc)});
this.layout();
if (((this.clouds.length == 0) || (this.painted == ''))) { { dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.0)), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.12)), 'r': 46.0, 'v': 5.0});
HxArr.push(l_g, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.25)), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.37)), 'r': 55.0, 'v': 6.7});
HxArr.push(l_g, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.5)), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.62)), 'r': 64.0, 'v': 8.4});
HxArr.push(l_g, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.75)), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.87)), 'r': 73.0, 'v': 10.1}); }
(this.clouds = l_g);
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < 70)) { dynamic l_p_ = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, <dynamic>[this.R(), this.R(), (this.R() * 6)]); } }
(this.glints = l_g__1); } } }
  dynamic size(dynamic l_w, dynamic l_h) { (this.painted = '');
if ((!(this.home == true) && (this.f != null))) { { dynamic l_x = this.S;
this.view0();
if ((this.planes.length > 0)) { { dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_m.to = null);
if ((l_m.state != 'air')) { (l_m.state = 'gone'); }
(l_m.way = <dynamic>[]); } } } } } }
  dynamic openEnd(dynamic l_s) { if (((hxField(this.f, 'wind') == 0) || (hxField(l_s, 'pad') == true))) { return 0; }
dynamic l_x = HxMath.cos(hxField(l_s, 'dir'));
dynamic l_y = HxMath.sin(hxField(l_s, 'dir'));
dynamic l_m = ((HxMath.abs(l_x) > HxMath.abs(l_y)) ? l_x : l_y);
return (((hxMod(this.wind, 2) == 1) ? (-1) : 1) * ((l_m > 0) ? 1 : (-1))); }
  dynamic apron(dynamic l_q) { return <String, dynamic>{'x': kg_U.clamp(hxField(l_q, 'x'), (hxField(this.T, 'x') - 24), ((hxField(this.T, 'x') + hxField(this.T, 'w')) + 24)), 'y': kg_U.clamp(hxField(l_q, 'y'), (hxField(this.T, 'y') - 24), ((hxField(this.T, 'y') + hxField(this.T, 'h')) + 24))}; }
  dynamic gate(dynamic l_m) { dynamic l_q = this.apron(<String, dynamic>{'x': l_m.x, 'y': l_m.y});
dynamic l_k = (0.15 + ((0.7 * hxMod(((l_m.look * 3) + l_m.col), 7)) / 6));
if ((hxField(this.T, 'w') > hxField(this.T, 'h'))) { return <String, dynamic>{'x': ((hxField(this.T, 'x') - 15) + ((hxField(this.T, 'w') + 30) * l_k)), 'y': ((hxField(l_q, 'y') < (hxField(this.T, 'y') + (hxField(this.T, 'h') / 2))) ? (hxField(this.T, 'y') - 15) : ((hxField(this.T, 'y') + hxField(this.T, 'h')) + 15))}; } else { return <String, dynamic>{'x': ((hxField(l_q, 'x') < (hxField(this.T, 'x') + (hxField(this.T, 'w') / 2))) ? (hxField(this.T, 'x') - 15) : ((hxField(this.T, 'x') + hxField(this.T, 'w')) + 15)), 'y': ((hxField(this.T, 'y') - 15) + ((hxField(this.T, 'h') + 30) * l_k))}; } }
  dynamic mover(dynamic l_k, dynamic l_q, dynamic l_c) { dynamic l_m = (kg_Plane()..nw_kg_Plane());
(l_m.kind = l_k);
(l_m.look = hxInt((this.R() * hxGet(kg_Tower.LOOK, l_k).length)));
(l_m.col = hxInt((this.R() * 6)));
(l_m.x = hxField(l_q, 'x'));
(l_m.y = hxField(l_q, 'y'));
(l_m.course = (l_m.nose = l_c));
(l_m.age = (this.R() * 3));
(l_m.id = hxPost(this.ids, this.ids = this.ids + 1));
return l_m; }
  dynamic call() { dynamic l_sum = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.f, 'mix');
while ((l_g < l_g__1.length)) { dynamic l_x = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_sum = (l_sum + l_x)); } }
dynamic l_k = hxInt((this.R() * l_sum));
dynamic l_i = 0;
while ((l_k >= hxGet(hxField(this.f, 'mix'), l_i))) { (l_k = (l_k - hxGet(hxField(this.f, 'mix'), hxPost(l_i, l_i = l_i + 1)))); }
dynamic l_at = null;
dynamic l_room = -1.0;
{ dynamic l_g__2 = 0;
while ((l_g__2 < 7)) { dynamic l_p_ = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_t = (0.15 + (0.7 * this.R()));
dynamic l_q = hxGet(<dynamic>[<String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * l_t)), 'y': hxField(this.V, 'y')}, <String, dynamic>{'x': (hxField(this.V, 'x') + hxField(this.V, 'w')), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * l_t))}, <String, dynamic>{'x': (hxField(this.V, 'x') + (hxField(this.V, 'w') * l_t)), 'y': (hxField(this.V, 'y') + hxField(this.V, 'h'))}, <String, dynamic>{'x': hxField(this.V, 'x'), 'y': (hxField(this.V, 'y') + (hxField(this.V, 'h') * l_t))}], hxInt((this.R() * 4)));
dynamic l_d = 1e9;
{ dynamic l_g__3 = 0;
dynamic l_g__4 = HxArr.concat(this.planes, this.coming);
while ((l_g__3 < l_g__4.length)) { dynamic l_m = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((l_m.state == 'air')) { (l_d = kg_U.min(l_d, kg_Tower.pd(l_m, l_q))); } } }
if ((l_d > l_room)) { { (l_room = l_d);
(l_at = l_q); } } } }
dynamic l_m__1 = this.mover(l_i, l_at, HxMath.atan2((((hxField(this.V, 'y') + (hxField(this.V, 'h') / 2)) + (((this.R() - 0.5) * hxField(this.V, 'h')) * 0.5)) - hxField(l_at, 'y')), (((hxField(this.V, 'x') + (hxField(this.V, 'w') / 2)) + (((this.R() - 0.5) * hxField(this.V, 'w')) * 0.5)) - hxField(l_at, 'x'))));
(l_m__1.wait = 2.4);
dynamic l_any = false;
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.planes;
while ((l_g__5 < l_g__6.length)) { dynamic l_x__1 = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
if ((l_x__1.medic > 0)) { (l_any = true); } } }
if (((((((hxField(this.f, 'medic') > 0) && (this.medics < (hxField(this.f, 'medic') * ((this.endless == true) ? 9 : 1)))) && (this.landed >= 3)) && !(l_any == true)) && (this.R() < 0.3)) && (l_i != 2))) { { (l_m__1.medic = 46);
hxPost(this.medics, this.medics = this.medics + 1);
this.a.sound('medic', null);
this.a.say(this.a.T('A medical flight! Bring it down before the others.', null), 4); } } else { this.a.sound('radio', 0.5); }
HxArr.push(this.coming, l_m__1); }
  dynamic wish() { dynamic l_gthis = this;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.S;
while ((l_g__1 < l_g__2.length)) { dynamic l_v = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((dynamic l_s) { if (((hxField(l_s, 'pad') == true) || (hxField(l_s, 'small') == true))) { return false; }
{ dynamic l_g__3 = 0;
dynamic l_g__4 = l_gthis.planes;
while ((l_g__3 < l_g__4.length)) { dynamic l_m = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((l_m.at == l_s)) { return false; } } }
return true; }(l_v) == true)) { HxArr.push(l_g, l_v); } } }
dynamic l_l = l_g;
if ((l_l.length == 0)) { return null; }
dynamic l_s__1 = kg_U.pick(l_l);
dynamic l_o = this.openEnd(l_s__1);
dynamic l_b = ((l_o != 0) ? (l_o < 0) : (this.R() < 0.5));
dynamic l_A = ((l_b == true) ? hxField(l_s__1, 'b') : hxField(l_s__1, 'a'));
dynamic l_z = ((l_b == true) ? -.06 : 0.06);
dynamic l_q = this.apron(<String, dynamic>{'x': (hxField(l_A, 'x') + ((hxField(hxField(l_s__1, 'b'), 'x') - hxField(hxField(l_s__1, 'a'), 'x')) * l_z)), 'y': (hxField(l_A, 'y') + ((hxField(hxField(l_s__1, 'b'), 'y') - hxField(hxField(l_s__1, 'a'), 'y')) * l_z))});
dynamic l_m__1 = this.mover((((this.R() < 0.3) && (hxGet(hxField(this.f, 'mix'), 2) > 0)) ? 2 : 1), l_q, 0);
dynamic l_l2 = kg_Tower.dist(l_q, l_A);
if ((l_l2 == 0)) { (l_l2 = 1); }
dynamic l_g__5 = this.gate(l_m__1);
(l_m__1.x = hxField(l_g__5, 'x'));
(l_m__1.y = hxField(l_g__5, 'y'));
(l_m__1.state = 'out');
(l_m__1.high = 0);
(l_m__1.shown = 0);
(l_m__1.at = l_s__1);
(l_m__1.fromB = l_b);
(l_m__1.hold = <String, dynamic>{'x': (hxField(l_A, 'x') + (((hxField(l_q, 'x') - hxField(l_A, 'x')) / l_l2) * 34)), 'y': (hxField(l_A, 'y') + (((hxField(l_q, 'y') - hxField(l_A, 'y')) / l_l2) * 34))});
(l_m__1.way = <dynamic>[l_q, l_m__1.hold]);
(l_m__1.nose = (l_m__1.course = HxMath.atan2((hxField(l_q, 'y') - l_m__1.y), (hxField(l_q, 'x') - l_m__1.x))));
HxArr.push(this.planes, l_m__1); }
  dynamic busy(dynamic l_s) { { dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((((l_m.to == l_s) && (((l_m.state == 'land') && (l_m.along < (hxField(l_s, 'len') * 0.82))) || ((l_m.state == 'air') && (this.rest(l_m) < 78)))) || ((l_m.at == l_s) && ((l_m.state == 'line') || (l_m.state == 'take'))))) { return true; } } }
return false; }
  dynamic rest(dynamic l_m) { dynamic l_l = 0.0;
dynamic l_q = <String, dynamic>{'x': l_m.x, 'y': l_m.y};
{ dynamic l_g = 0;
dynamic l_g__1 = l_m.way;
while ((l_g < l_g__1.length)) { dynamic l_w = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_l = (l_l + kg_Tower.dist(l_q, l_w)));
(l_q = l_w); } }
return l_l; }
  dynamic safe(dynamic l_m) { hxPost(this.landed, this.landed = this.landed + 1);
hxPost(this.streak, this.streak = this.streak + 1);
if ((l_m.medic > 0)) { { this.a.sound('good', null);
this.a.say(this.a.T('Well done! The sick will be helped in time.', null), 3);
(l_m.medic = 0); } } else { if ((hxMod(this.streak, 5) == 0)) { { this.a.sound('good', null);
this.a.say(this.a.T('{0} safe in a row!', <dynamic>[this.streak]), 2); } } } }
  dynamic play(dynamic l_dt) { if ((this.ended == true)) { { { dynamic l_g = 0;
dynamic l_g__1 = this.puffs;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(hxPut(l_q, 't', (hxField(l_q, 't') + l_dt))); } }
return true; } }
(l_dt = (l_dt * this.fastX));
dynamic l_k = HxMath.ceil((l_dt / 0.03));
if ((l_k < 1)) { (l_k = 1); }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_k;
while ((l_g__2 < l_g__3)) { dynamic l_p_ = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (!(this.ended == true)) { this.go((l_dt / l_k)); } } }
if (!(this.ended == true)) { { dynamic l_nj = 0;
dynamic l_nh = 0;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.planes;
while ((l_g__4 < l_g__5.length)) { dynamic l_m = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if (((l_m.kind == 3) && (l_m.high > 0))) { (l_nh = l_nh + 1); } else { if ((l_m.state == 'air')) { (l_nj = l_nj + 1); } } } }
this.a.loop('tune1', 0.3);
this.a.loop('jet', kg_U.min(0.7, (0.1 + (l_nj * 0.08))));
this.a.loop('rotor', ((l_nh > 0) ? 0.5 : 0));
this.a.loop('rain', (((hxField(this.f, 'rain') > 0) || (hxField(this.f, 'storms') > 0)) ? 0.7 : 0));
this.a.loop('wind', (((hxField(this.f, 'storms') > 0) || (hxField(this.f, 'ground') == 'snow')) ? 0.4 : ((hxField(this.f, 'wind') > 0) ? 0.25 : 0.1)));
if (((hxField(this.f, 'storms') > 0) && (this.R() < 0.0012))) { this.a.sound('thunder', 0.8); } } }
return true; }
  dynamic go(dynamic l_dt) { dynamic l_gthis = this;
(this.tm = (this.tm + l_dt));
(this.next = (this.next - l_dt));
(this.shk = kg_U.max(0, (this.shk - l_dt)));
dynamic l_goal = ((this.endless == true) ? 1000000 : hxField(this.f, 'goal'));
dynamic l_up = this.coming.length;
{ dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_m.state == 'air')) { (l_up = l_up + 1); } } }
dynamic l_k = kg_U.clamp((this.landed / ((this.endless == true) ? 40 : hxField(this.f, 'goal'))), 0, 1);
if (((this.next <= 0) || ((l_up == 0) && (this.next > 2.5)))) { { if ((((this.landed + l_up) < (l_goal + 3)) && (l_up < 9))) { this.call(); }
(this.next = ((hxField(this.f, 'slow') + ((hxField(this.f, 'fast') - hxField(this.f, 'slow')) * l_k)) * (0.85 + (0.3 * this.R())))); } }
if ((((hxField(this.f, 'leave') > 0) && (this.tm > (12 + (this.sent * ((this.endless == true) ? 26 : 22))))) && ((this.endless == true) || (this.sent < hxField(this.f, 'leave'))))) { { hxPost(this.sent, this.sent = this.sent + 1);
this.wish(); } }
if ((((hxField(this.f, 'wind') > 0) && !(this.turned == true)) && (((this.endless == true) ? (this.tm > (this.windT + 60)) : (this.landed >= (hxField(this.f, 'goal') / 2))) == true))) { { (this.windT = this.tm);
(this.turned = !(this.endless == true));
hxPost(this.wind, this.wind = this.wind + 1);
this.a.sound('step', null);
this.a.say(this.a.T('The wind turns! Use the other end of the runway.', null), 5);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.planes;
while ((l_g__2 < l_g__3.length)) { dynamic l_m__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if (((((l_m__1.state == 'air') && (l_m__1.to != null)) && !(hxField(l_m__1.to, 'pad') == true)) && (this.rest(l_m__1) > 60))) { { (l_m__1.way = <dynamic>[]);
(l_m__1.to = null); } }
if (((l_m__1.state == 'out') || (l_m__1.state == 'hold'))) { { dynamic l_b = (this.openEnd(l_m__1.at) < 0);
if ((l_b != l_m__1.fromB)) { { (l_m__1.fromB = l_b);
dynamic l_A = ((l_b == true) ? hxField(l_m__1.at, 'b') : hxField(l_m__1.at, 'a'));
dynamic l_q = this.apron(l_A);
dynamic l_l = kg_Tower.dist(l_q, l_A);
if ((l_l == 0)) { (l_l = 1); }
(l_m__1.hold = <String, dynamic>{'x': (hxField(l_A, 'x') + (((hxField(l_q, 'x') - hxField(l_A, 'x')) / l_l) * 34)), 'y': (hxField(l_A, 'y') + (((hxField(l_q, 'y') - hxField(l_A, 'y')) / l_l) * 34))});
(l_m__1.way = <dynamic>[this.apron(<String, dynamic>{'x': l_m__1.x, 'y': l_m__1.y}), l_q, l_m__1.hold]);
(l_m__1.state = 'out'); } } } } } } } }
dynamic l_g__4 = <dynamic>[];
{ dynamic l_g__5 = 0;
dynamic l_g__6 = this.coming;
while ((l_g__5 < l_g__6.length)) { dynamic l_v = hxGet(l_g__6, l_g__5);
(l_g__5 = l_g__5 + 1);
(l_v.wait = (l_v.wait - l_dt));
dynamic l_tmp;
if ((l_v.wait > 0)) { (l_tmp = true); } else { { HxArr.push(l_gthis.planes, l_v);
(l_tmp = false); } }
if ((l_tmp == true)) { HxArr.push(l_g__4, l_v); } } }
(this.coming = l_g__4);
{ dynamic l_g__7 = 0;
dynamic l_g__8 = this.storms.length;
while ((l_g__7 < l_g__8)) { dynamic l_i = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_s = hxGet(this.storms, l_i);
(hxPut(l_s, 'x', (hxField(l_s, 'x') + (7 * l_dt))));
(hxPut(l_s, 'y', (hxField(l_s, 'y') + (((hxMod(l_i, 2) == 1) ? (-3) : 3) * l_dt))));
if ((hxField(l_s, 'x') > ((hxField(this.V, 'x') + hxField(this.V, 'w')) + 60))) { { (hxPut(l_s, 'x', (hxField(this.V, 'x') - 60)));
(hxPut(l_s, 'y', (hxField(this.V, 'y') + (hxField(this.V, 'h') * (0.2 + (0.6 * this.R())))))); } } } }
{ dynamic l_g__9 = 0;
dynamic l_g__10 = this.clouds;
while ((l_g__9 < l_g__10.length)) { dynamic l_q__1 = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
(hxPut(l_q__1, 'x', (hxField(l_q__1, 'x') + (hxField(l_q__1, 'v') * l_dt))));
if ((hxField(l_q__1, 'x') > ((hxField(this.V, 'x') + hxField(this.V, 'w')) + 130))) { (hxPut(l_q__1, 'x', (hxField(this.V, 'x') - 130))); } } }
{ dynamic l_g__11 = 0;
dynamic l_g__12 = this.puffs;
while ((l_g__11 < l_g__12.length)) { dynamic l_q__2 = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
(hxPut(l_q__2, 't', (hxField(l_q__2, 't') + l_dt))); } }
dynamic l_g__13 = <dynamic>[];
{ dynamic l_g__14 = 0;
dynamic l_g__15 = this.puffs;
while ((l_g__14 < l_g__15.length)) { dynamic l_v__1 = hxGet(l_g__15, l_g__14);
(l_g__14 = l_g__14 + 1);
if ((hxField(l_v__1, 't') < hxField(l_v__1, 'life'))) { HxArr.push(l_g__13, l_v__1); } } }
(this.puffs = l_g__13);
{ dynamic l_g__16 = 0;
dynamic l_g__17 = this.planes;
while ((l_g__16 < l_g__17.length)) { dynamic l_m__2 = hxGet(l_g__17, l_g__16);
(l_g__16 = l_g__16 + 1);
(l_m__2.age = (l_m__2.age + l_dt));
{ final s_7 = l_m__2.state; if (s_7 == 'air') { this.fly(l_m__2, l_dt); } else if (s_7 == 'land') { this.down2(l_m__2, l_dt); } else if (s_7 == 'line') { this.line(l_m__2, l_dt); } else if (s_7 == 'out') { this.out(l_m__2, l_dt); } else if (s_7 == 'take') { this.take(l_m__2, l_dt); } else if (s_7 == 'taxi') { this.roll(l_m__2, l_dt); } else {  } } } }
dynamic l_g__18 = <dynamic>[];
{ dynamic l_g__19 = 0;
dynamic l_g__20 = this.planes;
while ((l_g__19 < l_g__20.length)) { dynamic l_v__2 = hxGet(l_g__20, l_g__19);
(l_g__19 = l_g__19 + 1);
if ((l_v__2.state != 'gone')) { HxArr.push(l_g__18, l_v__2); } } }
(this.planes = l_g__18);
this.watch();
if ((!(this.ended == true) && ((this.landed + this.left) >= l_goal))) { this.finish(true); } }
  dynamic fly(dynamic l_m, dynamic l_dt) { dynamic l_g = (hxGet(kg_Tower.SPEED, l_m.kind) * l_dt);
dynamic l_c0 = l_m.nose;
if (((((!(l_m.inside == true) && (l_m.x > (hxField(this.V, 'x') + 12))) && (l_m.x < ((hxField(this.V, 'x') + hxField(this.V, 'w')) - 12))) && (l_m.y > (hxField(this.V, 'y') + 12))) && (l_m.y < ((hxField(this.V, 'y') + hxField(this.V, 'h')) - 12)))) { (l_m.inside = true); }
if ((l_m.medic > 0)) { { (l_m.medic = (l_m.medic - l_dt));
if ((l_m.medic <= 0)) { { (l_m.medic = 0);
hxPost(this.scares, this.scares = this.scares + 1);
(this.streak = 0);
this.a.sound('sad', null);
this.a.say(this.a.T('The medical flight waited too long.', null), 3); } } } }
{ dynamic l_g__1 = 0;
dynamic l_g__2 = this.storms;
while ((l_g__1 < l_g__2.length)) { dynamic l_s = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((l_m.way.length > 0) && (kg_Tower.pd(l_m, l_s) < 36))) { { (l_m.way = <dynamic>[]);
(l_m.to = null); } } } }
while (((l_g > 0) && (l_m.way.length > 0))) { dynamic l_q = hxGet(l_m.way, 0);
dynamic l_d = kg_Tower.pd(l_m, l_q);
if ((l_d > 0.01)) { (l_m.course = HxMath.atan2((hxField(l_q, 'y') - l_m.y), (hxField(l_q, 'x') - l_m.x))); }
if ((l_d > l_g)) { { (l_m.x = (l_m.x + (((hxField(l_q, 'x') - l_m.x) / l_d) * l_g)));
(l_m.y = (l_m.y + (((hxField(l_q, 'y') - l_m.y) / l_d) * l_g)));
(l_g = 0); } } else { { (l_m.x = hxField(l_q, 'x'));
(l_m.y = hxField(l_q, 'y'));
HxArr.shift(l_m.way);
(l_g = (l_g - l_d)); } } }
if (((l_m.way.length == 0) && (l_m.to != null))) { { dynamic l_s__1 = l_m.to;
if (!(hxField(l_s__1, 'pad') == true)) { { dynamic l_g__3 = 0;
dynamic l_g__4 = this.planes;
while ((l_g__3 < l_g__4.length)) { dynamic l_x = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((((l_x != l_m) && (l_x.at == l_s__1)) && ((l_x.state == 'line') || ((l_x.state == 'take') && (l_x.high < 0.2))))) { { (l_m.to = null);
hxPost(this.scares, this.scares = this.scares + 1);
(this.streak = 0);
this.a.sound('alarm', null);
this.a.say(this.a.T('The runway was not free. It flies around again.', null), 3);
return null; } } } } }
(l_m.state = 'land');
if ((this.held == l_m)) { (this.held = null); }
if (!(hxField(l_s__1, 'pad') == true)) { (l_m.course = (hxField(l_s__1, 'dir') + ((l_m.fromB == true) ? 3.141592653589793 : 0))); }
return null; } }
if ((l_g > 0)) { { if (((l_m.inside == true) && ((((l_m.x < (hxField(this.V, 'x') + 26)) || (l_m.x > ((hxField(this.V, 'x') + hxField(this.V, 'w')) - 26))) || (l_m.y < (hxField(this.V, 'y') + 26))) || (l_m.y > ((hxField(this.V, 'y') + hxField(this.V, 'h')) - 26))))) { (l_m.course = kg_Tower.turn(l_m.course, HxMath.atan2(((hxField(this.V, 'y') + (hxField(this.V, 'h') / 2)) - l_m.y), ((hxField(this.V, 'x') + (hxField(this.V, 'w') / 2)) - l_m.x)), (1.5 * l_dt))); }
(l_m.x = (l_m.x + (HxMath.cos(l_m.course) * l_g)));
(l_m.y = (l_m.y + (HxMath.sin(l_m.course) * l_g)));
if ((l_m.inside == true)) { { (l_m.x = kg_U.clamp(l_m.x, (hxField(this.V, 'x') + 4), ((hxField(this.V, 'x') + hxField(this.V, 'w')) - 4)));
(l_m.y = kg_U.clamp(l_m.y, (hxField(this.V, 'y') + 4), ((hxField(this.V, 'y') + hxField(this.V, 'h')) - 4))); } } } }
dynamic l_l = ((l_m.to != null) ? this.rest(l_m) : 1e9);
(l_m.high = ((l_l > 130) ? 1 : (0.32 + ((0.68 * l_l) / 130))));
(l_m.nose = kg_Tower.turn(l_m.nose, l_m.course, (4 * l_dt)));
(l_m.bank = (l_m.bank + ((kg_U.clamp((((l_m.nose - l_c0) / l_dt) * 0.8), (-1), 1) - l_m.bank) * kg_U.min(1, (6 * l_dt)))));
(l_m.tr = (l_m.tr - l_dt));
if ((l_m.tr <= 0)) { { (l_m.tr = 0.16);
dynamic l_z = (hxGet(kg_Tower.SIZE, l_m.kind) * 0.3);
HxArr.push(l_m.trail, <String, dynamic>{'x': (l_m.x - (HxMath.cos(l_m.nose) * l_z)), 'y': (l_m.y - (HxMath.sin(l_m.nose) * l_z))});
if ((l_m.trail.length > 16)) { HxArr.shift(l_m.trail); } } } }
  dynamic down2(dynamic l_m, dynamic l_dt) { dynamic l_s = l_m.to;
dynamic l_was = l_m.high;
(l_m.nose = kg_Tower.turn(l_m.nose, l_m.course, (5 * l_dt)));
(l_m.bank = (l_m.bank * 0.9));
if ((l_m.trail.length > 0)) { HxArr.shift(l_m.trail); }
if ((hxField(l_s, 'pad') == true)) { { (l_m.high = kg_U.max(0, (l_m.high - (l_dt * 0.4))));
if (((l_was > 0) && (l_m.high == 0))) { { this.safe(l_m);
this.a.sound('tyre', 0.5); } }
if ((l_m.high == 0)) { { (l_m.along = (l_m.along + l_dt));
if ((l_m.along > 1.6)) { (l_m.shown = kg_U.max(0, (l_m.shown - l_dt))); }
if ((l_m.shown == 0)) { (l_m.state = 'gone'); } } }
return null; } }
dynamic l_A = ((l_m.fromB == true) ? hxField(l_s, 'b') : hxField(l_s, 'a'));
dynamic l_B = ((l_m.fromB == true) ? hxField(l_s, 'a') : hxField(l_s, 'b'));
dynamic l_k = (l_m.along / hxField(l_s, 'len'));
(l_m.along = (l_m.along + (((hxGet(kg_Tower.SPEED, l_m.kind) * 1.25) * ((l_k < 0.2) ? 1 : kg_U.max(0.28, (1 - ((l_k - 0.2) * 1.45))))) * l_dt)));
(l_k = (l_m.along / hxField(l_s, 'len')));
(l_m.x = (hxField(l_A, 'x') + ((hxField(l_B, 'x') - hxField(l_A, 'x')) * l_k)));
(l_m.y = (hxField(l_A, 'y') + ((hxField(l_B, 'y') - hxField(l_A, 'y')) * l_k)));
(l_m.high = kg_U.max(0, (0.32 * (1 - (l_k / 0.17)))));
if (((l_was > 0) && (l_m.high == 0))) { { this.safe(l_m);
this.a.sound('tyre', null);
{ { dynamic l_q = 1;
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x - (((HxMath.sin(l_m.course) * hxGet(kg_Tower.SIZE, l_m.kind)) * 0.1) * l_q)), 'y': (l_m.y + (((HxMath.cos(l_m.course) * hxGet(kg_Tower.SIZE, l_m.kind)) * 0.1) * l_q)), 't': 0, 'life': 1.2, 'r': 13}); }
{ dynamic l_q__1 = (-1);
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x - (((HxMath.sin(l_m.course) * hxGet(kg_Tower.SIZE, l_m.kind)) * 0.1) * l_q__1)), 'y': (l_m.y + (((HxMath.cos(l_m.course) * hxGet(kg_Tower.SIZE, l_m.kind)) * 0.1) * l_q__1)), 't': 0, 'life': 1.2, 'r': 13}); } }
if ((hxField(this.f, 'rain') > 0)) { { HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8});
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8});
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8});
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8});
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8});
HxArr.push(this.puffs, <String, dynamic>{'x': (l_m.x + ((this.R() - 0.5) * 16)), 'y': (l_m.y + ((this.R() - 0.5) * 16)), 't': 0, 'life': 0.9, 'r': 8}); } } } }
if ((l_k > 0.8)) { { (l_m.state = 'taxi');
(l_m.way = <dynamic>[this.apron(<String, dynamic>{'x': l_m.x, 'y': l_m.y}), this.gate(l_m)]); } } }
  dynamic drive(dynamic l_m, dynamic l_v, dynamic l_dt) { dynamic l_g = (l_v * l_dt);
while (((l_g > 0) && (l_m.way.length > 0))) { dynamic l_q = hxGet(l_m.way, 0);
dynamic l_d = kg_Tower.pd(l_m, l_q);
if ((l_d > 0.01)) { (l_m.course = HxMath.atan2((hxField(l_q, 'y') - l_m.y), (hxField(l_q, 'x') - l_m.x))); }
if ((l_d > l_g)) { { (l_m.x = (l_m.x + (((hxField(l_q, 'x') - l_m.x) / l_d) * l_g)));
(l_m.y = (l_m.y + (((hxField(l_q, 'y') - l_m.y) / l_d) * l_g)));
(l_g = 0); } } else { { (l_m.x = hxField(l_q, 'x'));
(l_m.y = hxField(l_q, 'y'));
HxArr.shift(l_m.way);
(l_g = (l_g - l_d)); } } }
(l_m.nose = kg_Tower.turn(l_m.nose, l_m.course, (2.8 * l_dt))); }
  dynamic roll(dynamic l_m, dynamic l_dt) { this.drive(l_m, 17, l_dt);
if (((l_m.way.length == 0) || ((l_m.way.length == 1) && (kg_Tower.pd(l_m, hxGet(l_m.way, 0)) < 14)))) { (l_m.shown = kg_U.max(0, (l_m.shown - (l_dt * 0.9)))); }
if ((l_m.shown == 0)) { (l_m.state = 'gone'); } }
  dynamic out(dynamic l_m, dynamic l_dt) { (l_m.shown = kg_U.min(1, (l_m.shown + l_dt)));
this.drive(l_m, 20, l_dt);
if ((l_m.way.length == 0)) { { (l_m.state = 'hold');
this.a.sound('radio', 0.5);
if (((this.left + this.sent) < 3)) { this.a.say(this.a.T('A plane at the runway wants to leave. Tap it when the runway is free.', null), 6); } } } }
  dynamic line(dynamic l_m, dynamic l_dt) { this.drive(l_m, 26, l_dt);
if ((l_m.way.length == 0)) { { (l_m.course = (hxField(l_m.at, 'dir') + ((l_m.fromB == true) ? 3.141592653589793 : 0)));
dynamic l_d = hxMod((l_m.nose - l_m.course), 6.283185307179586);
if ((l_d > 3.141592653589793)) { (l_d = (l_d - 6.283185307179586)); }
if ((l_d < -3.14159265358979312)) { (l_d = (l_d + 6.283185307179586)); }
if ((HxMath.abs(l_d) < 0.06)) { { (l_m.state = 'take');
(l_m.v = 6);
(l_m.along = 0);
this.a.sound('roar', null); } } } } }
  dynamic take(dynamic l_m, dynamic l_dt) { (l_m.nose = kg_Tower.turn(l_m.nose, l_m.course, (3 * l_dt)));
(l_m.v = kg_U.min(78, (l_m.v + (24 * l_dt))));
(l_m.along = (l_m.along + (l_m.v * l_dt)));
(l_m.x = (l_m.x + ((HxMath.cos(l_m.course) * l_m.v) * l_dt)));
(l_m.y = (l_m.y + ((HxMath.sin(l_m.course) * l_m.v) * l_dt)));
if ((l_m.along > (hxField(l_m.at, 'len') * 0.55))) { (l_m.high = kg_U.min(1, (l_m.high + (l_dt * 0.5)))); }
if (((((l_m.x < (hxField(this.V, 'x') - 50)) || (l_m.x > ((hxField(this.V, 'x') + hxField(this.V, 'w')) + 50))) || (l_m.y < (hxField(this.V, 'y') - 50))) || (l_m.y > ((hxField(this.V, 'y') + hxField(this.V, 'h')) + 50)))) { { (l_m.state = 'gone');
hxPost(this.left, this.left = this.left + 1);
hxPost(this.streak, this.streak = this.streak + 1); } } }
  dynamic watch() { dynamic l_l = <dynamic>[];
dynamic l_now = HxStringMap();
{ dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
(l_m.warn = false);
if (((l_m.state == 'air') && (l_m.inside == true))) { HxArr.push(l_l, l_m); } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_l.length;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
{ dynamic l_g__4 = (l_i + 1);
dynamic l_g__5 = l_l.length;
while ((l_g__4 < l_g__5)) { dynamic l_j = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_A = hxGet(l_l, l_i);
dynamic l_B = hxGet(l_l, l_j);
dynamic l_d = kg_U.hyp((l_A.x - l_B.x), (l_A.y - l_B.y));
dynamic l_r = ((hxGet(kg_Tower.SIZE, l_A.kind) + hxGet(kg_Tower.SIZE, l_B.kind)) * 0.33);
if ((l_d < l_r)) { { (this.met = <dynamic>[l_A, l_B]);
this.finish(false);
return null; } }
if ((l_d > (l_r + 26))) { continue; }
dynamic l_k = hxAdd(hxAdd(l_A.id, '|'), l_B.id);
l_now.set(l_k, true);
(l_A.warn = (l_B.warn = true));
if (!(this.near.exists(l_k) == true)) { { hxPost(this.scares, this.scares = this.scares + 1);
(this.streak = 0);
this.a.sound('alarm', null);
(this.shk = 0.25); } } } } } }
(this.near = l_now); }
  dynamic finish(dynamic l_won) { dynamic l_gthis = this;
(this.ended = true);
(this.over = true);
(this.run = false);
(this.held = null);
this.p.still();
this.a.sound(((l_won == true) ? 'win' : 'alarm'), null);
dynamic l_i = this.n;
dynamic l_e = this.endless;
this.a.after(((l_won == true) ? 0.7 : 1.3), () { if (((!(l_gthis.home == true) && (l_gthis.ended == true)) && (l_gthis.n == l_i))) { l_gthis.done(l_i, l_e, l_won); } }); }
  dynamic done(dynamic l_i, dynamic l_e, dynamic l_won) { dynamic l_gthis = this;
dynamic l_tot = (this.landed + this.left);
dynamic l_s = (!(l_won == true) ? 0 : ((this.scares == 0) ? 3 : ((this.scares < 3) ? 2 : 1)));
dynamic l_back = <String, dynamic>{'t': this.a.T('All airports', null), 'f': this.goHome, 'main': false};
if ((l_e == true)) { { dynamic l_nw = (l_tot > this.rec(l_i));
if ((l_nw == true)) { { HxReflect.setField(hxField(this.D, 'e'), hxField(hxGet(kg_Tower.FIELDS, l_i), 'id'), l_tot);
this.a.keep('tower', this.D);
this.a.confetti(); } }
this.a.show('∞', this.a.T('{0} are safe', <dynamic>[l_tot]), ((l_nw == true) ? this.a.T('A new record!', null) : this.a.T('Your record: {0}', <dynamic>[this.rec(l_i)])), <dynamic>[<String, dynamic>{'t': hxAdd('↻ ', this.a.T('Try again', null)), 'f': () { l_gthis.shift(l_i, true); }, 'main': true}, l_back], this.goHome, null);
return null; } }
if (!(l_won == true)) { { this.a.show('⚠️', this.a.T('Too close!', null), hxAdd(hxAdd(this.a.T('Both pilots turned away in time, and nobody is hurt.', null), ' '), this.a.T('{0} of {1} are safe', <dynamic>[l_tot, hxField(this.f, 'goal')])), <dynamic>[<String, dynamic>{'t': hxAdd('↻ ', this.a.T('Try again', null)), 'f': () { l_gthis.shift(l_i, false); }, 'main': true}, l_back], this.goHome, null);
return null; } }
if ((l_s > this.st(l_i))) { { HxReflect.setField(hxField(this.D, 's'), hxField(hxGet(kg_Tower.FIELDS, l_i), 'id'), l_s);
this.a.keep('tower', this.D); } }
dynamic l_c = 0;
dynamic l_c3 = 0;
{ { if ((this.st(0) > 0)) { (l_c = l_c + 1); }
if ((this.st(0) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(1) > 0)) { (l_c = l_c + 1); }
if ((this.st(1) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(2) > 0)) { (l_c = l_c + 1); }
if ((this.st(2) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(3) > 0)) { (l_c = l_c + 1); }
if ((this.st(3) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(4) > 0)) { (l_c = l_c + 1); }
if ((this.st(4) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(5) > 0)) { (l_c = l_c + 1); }
if ((this.st(5) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(6) > 0)) { (l_c = l_c + 1); }
if ((this.st(6) == 3)) { (l_c3 = l_c3 + 1); } }
{ if ((this.st(7) > 0)) { (l_c = l_c + 1); }
if ((this.st(7) == 3)) { (l_c3 = l_c3 + 1); } } }
dynamic l_nw__1 = this.prize(l_c, 8, l_c3);
if ((l_s == 3)) { this.a.confetti(); }
dynamic l_j = this.a.json('verses');
dynamic l_v = ((l_j == null) ? null : HxReflect.field(l_j, '§tower'));
if ((l_v == null)) { (l_v = <dynamic>['The LORD shall preserve thy going out and thy coming in from this time forth, and even for evermore.', 'Psalm 121:8']); }
dynamic l_b = <dynamic>[];
if ((l_i < 7)) { HxArr.push(l_b, <String, dynamic>{'t': hxAdd(this.a.T('Next: {0}', <dynamic>[this.a.T(hxField(hxGet(kg_Tower.FIELDS, (l_i + 1)), 'name'), null)]), ((this.a.rtl == true) ? ' ←' : ' →')), 'f': () { l_gthis.shift((l_i + 1), false); }, 'main': true}); }
HxArr.push(l_b, <String, dynamic>{'t': hxAdd('∞ ', this.a.T('Endless sky', null)), 'f': () { l_gthis.shift(l_i, true); }, 'main': false});
HxArr.push(l_b, l_back);
this.a.show('🗼', this.a.T('Everybody is safe.', null), hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(((this.scares == 0) ? this.a.T('Nobody ever came too close. A perfect shift!', null) : this.a.T('Mistakes: {0}. Make none for three stars.', <dynamic>[this.scares])), '\n\n'), HxStd.string(hxGet(l_v, 0))), '\n'), HxStd.string(hxGet(l_v, 1))), ((l_nw__1 == true) ? hxAdd('\n\n🏆 ', this.a.T('You earned a new trophy!', null)) : '')), l_b, this.goHome, this.starCard(l_s)); }
  dynamic world(dynamic l_x, dynamic l_y) { return <String, dynamic>{'x': ((l_x / this.sc) + hxField(this.V, 'x')), 'y': ((l_y / this.sc) + hxField(this.V, 'y'))}; }
  dynamic press(dynamic l_x, dynamic l_y) { if ((this.ended == true)) { return null; }
dynamic l_q = this.world(l_x, l_y);
dynamic l_b = null;
dynamic l_d = kg_U.max(34, (34 / this.sc));
{ dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((l_m.state == 'air') || (l_m.state == 'hold'))) { { dynamic l_z = kg_Tower.pd(l_m, l_q);
if ((l_z < l_d)) { { (l_d = l_z);
(l_b = l_m); } } } } } }
if ((l_b == null)) { return null; }
if ((l_b.state == 'hold')) { { if ((this.busy(l_b.at) == true)) { { this.a.sound('alarm', 0.6);
this.a.say(this.a.T('Wait: the runway is not free yet.', null), 2); } } else { { dynamic l_A = ((l_b.fromB == true) ? hxField(l_b.at, 'b') : hxField(l_b.at, 'a'));
(l_b.way = <dynamic>[<String, dynamic>{'x': hxField(l_A, 'x'), 'y': hxField(l_A, 'y')}]);
(l_b.state = 'line');
this.a.sound('fix', null); } }
return null; } }
(l_b.way = <dynamic>[]);
(l_b.to = null);
(this.held = l_b);
this.a.sound('tap', 0.5); }
  dynamic drag(dynamic l_x, dynamic l_y) { dynamic l_m = this.held;
if (((l_m == null) || (l_m.state != 'air'))) { return null; }
dynamic l_q = this.world(l_x, l_y);
dynamic l_l = l_m.way.length;
dynamic l_x0 = ((l_l > 0) ? hxField(hxGet(l_m.way, (l_l - 1)), 'x') : l_m.x);
dynamic l_y0 = ((l_l > 0) ? hxField(hxGet(l_m.way, (l_l - 1)), 'y') : l_m.y);
dynamic l_k = HxMath.ceil((kg_U.hyp((hxField(l_q, 'x') - l_x0), (hxField(l_q, 'y') - l_y0)) / 14));
{ dynamic l_g = 1;
dynamic l_g__1 = (l_k + 1);
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
if ((this.trace2(l_m, <String, dynamic>{'x': (l_x0 + (((hxField(l_q, 'x') - l_x0) * l_i) / l_k)), 'y': (l_y0 + (((hxField(l_q, 'y') - l_y0) * l_i) / l_k))}) == true)) { { (this.held = null);
if ((l_m.to != null)) { this.a.sound('fix', null); }
break; } } } } }
  dynamic release(dynamic l_x, dynamic l_y) { (this.held = null); }
  dynamic trace2(dynamic l_m, dynamic l_q) { if ((l_m.to != null)) { return true; }
dynamic l_l = l_m.way.length;
dynamic l_A = ((l_l > 0) ? hxGet(l_m.way, (l_l - 1)) : <String, dynamic>{'x': l_m.x, 'y': l_m.y});
if ((kg_Tower.dist(l_A, l_q) < 5)) { return false; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.S;
while ((l_g < l_g__1.length)) { dynamic l_s = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (!(this.takes(l_s, l_m.kind) == true)) { continue; }
dynamic l_o = this.openEnd(l_s);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = ((hxField(l_s, 'pad') == true) ? 1 : 2);
while ((l_g__2 < l_g__3)) { dynamic l_b = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if (((l_o != 0) && ((l_o < 0) != (l_b == 1)))) { continue; }
dynamic l_e = ((l_b == 1) ? hxField(l_s, 'b') : hxField(l_s, 'a'));
dynamic l_z = ((l_b == 1) ? hxField(l_s, 'a') : hxField(l_s, 'b'));
if ((kg_Tower.dist(l_q, l_e) > 25)) { continue; }
if ((!(hxField(l_s, 'pad') == true) && ((((((hxField(l_z, 'x') - hxField(l_e, 'x')) * (hxField(l_q, 'x') - hxField(l_A, 'x'))) + ((hxField(l_z, 'y') - hxField(l_e, 'y')) * (hxField(l_q, 'y') - hxField(l_A, 'y')))) / hxField(l_s, 'len')) / kg_Tower.dist(l_q, l_A)) < -.2))) { continue; }
HxArr.push(l_m.way, <String, dynamic>{'x': hxField(l_e, 'x'), 'y': hxField(l_e, 'y')});
(l_m.to = l_s);
(l_m.fromB = (l_b == 1));
return true; } } } }
HxArr.push(l_m.way, l_q);
return false; }
  dynamic helper() { dynamic l_g = 0;
dynamic l_g__1 = this.planes;
while ((l_g < l_g__1.length)) { dynamic l_m = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if (((l_m.state == 'hold') && !(this.busy(l_m.at) == true))) { { dynamic l_far = true;
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.planes;
while ((l_g__2 < l_g__3.length)) { dynamic l_x = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((((l_x.to == l_m.at) && (l_x.state == 'air')) && ((this.rest(l_x) / hxGet(kg_Tower.SPEED, l_x.kind)) < 9))) { (l_far = false); } } }
if ((l_far == true)) { { dynamic l_A = ((l_m.fromB == true) ? hxField(l_m.at, 'b') : hxField(l_m.at, 'a'));
(l_m.way = <dynamic>[<String, dynamic>{'x': hxField(l_A, 'x'), 'y': hxField(l_A, 'y')}]);
(l_m.state = 'line'); } } } }
if ((((l_m.state != 'air') || (l_m.to != null)) || !(l_m.inside == true))) { continue; }
dynamic l_bt = 1e9;
dynamic l_bs = null;
dynamic l_bb = false;
dynamic l_bw = null;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = this.S;
while ((l_g__4 < l_g__5.length)) { dynamic l_s = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if (!(this.takes(l_s, l_m.kind) == true)) { continue; }
dynamic l_o = this.openEnd(l_s);
dynamic l_fr = -9.0;
{ dynamic l_g__6 = 0;
dynamic l_g__7 = this.planes;
while ((l_g__6 < l_g__7.length)) { dynamic l_x__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if (((l_x__1.to == l_s) && (l_x__1.state == 'air'))) { (l_fr = kg_U.max(l_fr, (this.rest(l_x__1) / hxGet(kg_Tower.SPEED, l_x__1.kind)))); }
if (((l_x__1.at == l_s) && ((l_x__1.state == 'line') || ((l_x__1.state == 'take') && (l_x__1.high < 0.2))))) { (l_fr = 1e8); } } }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = ((hxField(l_s, 'pad') == true) ? 1 : 2);
while ((l_g__8 < l_g__9)) { dynamic l_b = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
if (((l_o != 0) && ((l_o < 0) != (l_b == 1)))) { continue; }
dynamic l_A__1 = ((l_b == 1) ? hxField(l_s, 'b') : hxField(l_s, 'a'));
dynamic l_E = ((l_b == 1) ? hxField(l_s, 'a') : hxField(l_s, 'b'));
dynamic l_w = ((hxField(l_s, 'pad') == true) ? l_A__1 : <String, dynamic>{'x': (hxField(l_A__1, 'x') - (((hxField(l_E, 'x') - hxField(l_A__1, 'x')) / hxField(l_s, 'len')) * 62)), 'y': (hxField(l_A__1, 'y') - (((hxField(l_E, 'y') - hxField(l_A__1, 'y')) / hxField(l_s, 'len')) * 62))});
dynamic l_t = ((kg_Tower.pd(l_m, l_w) + kg_Tower.dist(l_w, l_A__1)) / hxGet(kg_Tower.SPEED, l_m.kind));
if ((l_t < (l_fr + 4.5))) { continue; }
if ((l_t < l_bt)) { { (l_bt = l_t);
(l_bs = l_s);
(l_bb = (l_b == 1));
(l_bw = ((hxField(l_s, 'pad') == true) ? <dynamic>[l_w] : <dynamic>[l_w, <String, dynamic>{'x': hxField(l_A__1, 'x'), 'y': hxField(l_A__1, 'y')}])); } } } } } }
if ((l_bs != null)) { { (l_m.way = l_bw);
(l_m.to = l_bs);
(l_m.fromB = l_bb); } } } }
  dynamic glowC(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_c) { this.p.begin();
this.p.arc(l_x, l_y, l_r, l_r, 0, 6.283185307179586);
this.p.grad(true, l_x, l_y, l_r, 0, <dynamic>[l_c, (l_c & 16777215)], <dynamic>[0, 1], false); }
  dynamic rr(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h, dynamic l_q, dynamic l_c) { this.p.begin();
this.p.round(l_x, l_y, l_w, l_h, l_q);
this.p.fill(l_c, false); }
  dynamic nearP(dynamic l_x, dynamic l_y, dynamic l_d) { if (((((l_x > (hxField(this.T, 'x') - l_d)) && (l_x < ((hxField(this.T, 'x') + hxField(this.T, 'w')) + l_d))) && (l_y > (hxField(this.T, 'y') - l_d))) && (l_y < ((hxField(this.T, 'y') + hxField(this.T, 'h')) + l_d)))) { return true; }
{ dynamic l_g = 0;
dynamic l_g__1 = this.S;
while ((l_g < l_g__1.length)) { dynamic l_s = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_ux = (hxField(hxField(l_s, 'b'), 'x') - hxField(hxField(l_s, 'a'), 'x'));
dynamic l_uy = (hxField(hxField(l_s, 'b'), 'y') - hxField(hxField(l_s, 'a'), 'y'));
dynamic l_k = ((hxField(l_s, 'pad') == true) ? 0 : kg_U.clamp(((((l_x - hxField(hxField(l_s, 'a'), 'x')) * l_ux) + ((l_y - hxField(hxField(l_s, 'a'), 'y')) * l_uy)) / (hxField(l_s, 'len') * hxField(l_s, 'len'))), 0, 1));
if ((kg_U.hyp(((l_x - hxField(hxField(l_s, 'a'), 'x')) - (l_ux * l_k)), ((l_y - hxField(hxField(l_s, 'a'), 'y')) - (l_uy * l_k))) < l_d)) { return true; } } }
return false; }
  dynamic ground(dynamic l_still) { dynamic l_gthis = this;
dynamic l_g = hxField(this.f, 'ground');
dynamic l_r = kg_U.rng(((((l_g.length * 977) + (this.n * 131)) + (hxField(this.f, 'goal') * 7)) + (hxField(this.f, 'name').length * 31)));
dynamic l_snow = (l_g == 'snow');
dynamic l_C = ((l_g == 'green') ? <dynamic>[(-8411558), (-7096213), (-9727156)] : ((l_g == 'sea') ? <dynamic>[(-7165082), (-5915528), (-8546218)] : ((l_g == 'desert') ? <dynamic>[(-2507642), (-1651558), (-3561104)] : <dynamic>[(-1840402), (-591365), (-3418145)])));
dynamic l_tcx = (hxField(this.T, 'x') + (hxField(this.T, 'w') / 2));
dynamic l_tcy = (hxField(this.T, 'y') + (hxField(this.T, 'h') / 2));
(this.late_ = <dynamic>[]);
(this.cars = <dynamic>[]);
(this.coast = <dynamic>[]);
dynamic l_tree; l_tree = (dynamic l_x, dynamic l_y, dynamic l_s) { dynamic l_q = ((l_snow == true) ? <dynamic>[(-11571356), (-2299670)] : ((l_g == 'desert') ? <dynamic>[(-9467318), (-7362465)] : <dynamic>[(-12620998), (-10514613)]));
l_gthis.a.disc((l_x + (l_s * 0.55)), (l_y + (l_s * 0.7)), l_s, 1024070676);
l_gthis.a.disc(l_x, l_y, l_s, hxGet(l_q, 0));
l_gthis.a.disc((l_x - (l_s * 0.25)), (l_y - (l_s * 0.3)), (l_s * 0.6), hxGet(l_q, 1));
l_gthis.a.disc((l_x - (l_s * 0.4)), (l_y - (l_s * 0.45)), (l_s * 0.26), 956301311); };
this.rr(hxField(this.V, 'x'), hxField(this.V, 'y'), hxField(this.V, 'w'), hxField(this.V, 'h'), 0, hxGet(l_C, 0));
if (((l_g == 'green') || (l_g == 'sea'))) { { dynamic l_g__1 = HxMath.floor((hxField(this.V, 'y') / 88));
dynamic l_g__2 = HxMath.ceil(((hxField(this.V, 'y') + hxField(this.V, 'h')) / 88));
while ((l_g__1 < l_g__2)) { dynamic l_yy = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
{ dynamic l_g__3 = HxMath.floor((hxField(this.V, 'x') / 88));
dynamic l_g__4 = HxMath.ceil(((hxField(this.V, 'x') + hxField(this.V, 'w')) / 88));
while ((l_g__3 < l_g__4)) { dynamic l_xx = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_qx = ((l_xx * 88) + (l_r() * 10));
dynamic l_qy = ((l_yy * 88) + (l_r() * 10));
dynamic l_qw = (80 - (l_r() * 24));
dynamic l_qh = (80 - (l_r() * 24));
this.rr(l_qx, l_qy, l_qw, l_qh, 6, kg_U.al(hxGet(<dynamic>[hxGet(l_C, 1), hxGet(l_C, 2), (-4604306), (-7952288), (-3686788)], hxInt((l_r() * 5))), 0.55));
dynamic l_up = (l_r() < 0.5);
dynamic l_k = 5.0;
this.p.begin();
while ((l_k < ((l_up == true) ? l_qw : l_qh))) { if ((l_up == true)) { { this.p.to((l_qx + l_k), l_qy);
this.p.line((l_qx + l_k), (l_qy + l_qh)); } } else { { this.p.to(l_qx, (l_qy + l_k));
this.p.line((l_qx + l_qw), (l_qy + l_k)); } }
(l_k = (l_k + 5)); }
this.p.stroke(kg_U.al(hxGet(l_C, 2), 0.2), 1); } } } } } else { { dynamic l_g__5 = 0;
while ((l_g__5 < 150)) { dynamic l_i = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
this.p.save();
this.p.move((hxField(this.V, 'x') + (hxField(this.V, 'w') * l_r())), (hxField(this.V, 'y') + (hxField(this.V, 'h') * l_r())));
this.p.turn((-.35 + (l_r() * 0.3)));
dynamic l_dw = (40 + (l_r() * 90));
this.a.oval(0, 0, (l_dw / 2), (l_dw * 0.14), kg_U.al(((hxMod(l_i, 2) == 1) ? hxGet(l_C, 1) : hxGet(l_C, 2)), 0.3));
this.p.begin();
this.p.arc(0, 0, (l_dw / 2), (l_dw * 0.14), 3.141592653589793, 6.283185307179586);
this.p.stroke(kg_U.al(hxGet(l_C, 1), 0.5), 1.2);
this.p.restore(); } } }
this.p.begin();
this.p.round(hxField(this.V, 'x'), hxField(this.V, 'y'), hxField(this.V, 'w'), hxField(this.V, 'h'), 0);
this.p.grad(false, hxField(this.V, 'x'), hxField(this.V, 'y'), (hxField(this.V, 'x') + hxField(this.V, 'w')), (hxField(this.V, 'y') + hxField(this.V, 'h')), <dynamic>[956299478, 689186886], <dynamic>[0, 1], false);
dynamic l_tall = (hxField(this.V, 'h') >= hxField(this.V, 'w'));
if (!(l_still == true)) { { dynamic l_far = ((l_tall == true) ? ((hxField(this.V, 'x') + hxField(this.V, 'w')) - 26) : ((hxField(this.V, 'y') + hxField(this.V, 'h')) - 26));
{ { dynamic l_q_0 = 13.0;
dynamic l_q_1 = 520093696;
if ((l_tall == true)) { this.a.seg(l_far, hxField(this.V, 'y'), l_far, (hxField(this.V, 'y') + hxField(this.V, 'h')), hxInt(l_q_1), l_q_0); } else { this.a.seg(hxField(this.V, 'x'), l_far, (hxField(this.V, 'x') + hxField(this.V, 'w')), l_far, hxInt(l_q_1), l_q_0); } }
{ dynamic l_q_0__1 = 10.0;
dynamic l_q_1__1 = ((l_snow == true) ? (-5655365) : (-5725546));
if ((l_tall == true)) { this.a.seg(l_far, hxField(this.V, 'y'), l_far, (hxField(this.V, 'y') + hxField(this.V, 'h')), hxInt(l_q_1__1), l_q_0__1); } else { this.a.seg(hxField(this.V, 'x'), l_far, (hxField(this.V, 'x') + hxField(this.V, 'w')), l_far, hxInt(l_q_1__1), l_q_0__1); } } }
this.p.begin();
dynamic l_k__1 = 0.0;
while ((l_k__1 < ((l_tall == true) ? hxField(this.V, 'h') : hxField(this.V, 'w')))) { if ((l_tall == true)) { { this.p.to(l_far, (hxField(this.V, 'y') + l_k__1));
this.p.line(l_far, ((hxField(this.V, 'y') + l_k__1) + 7)); } } else { { this.p.to((hxField(this.V, 'x') + l_k__1), l_far);
this.p.line(((hxField(this.V, 'x') + l_k__1) + 7), l_far); } }
(l_k__1 = (l_k__1 + 15)); }
this.p.stroke((-1073741825), 1);
{ dynamic l_g__6 = 0;
while ((l_g__6 < 7)) { dynamic l_i__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_tmp = this.cars;
dynamic l_tmp__1 = l_r();
HxArr.push(l_tmp, <String, dynamic>{'far': (l_far + ((hxMod(l_i__1, 2) == 1) ? 2.7 : -2.7)), 'at': l_tmp__1, 'v': (((hxMod(l_i__1, 2) == 1) ? 1 : (-1)) * (0.018 + (l_r() * 0.02))), 'c': hxGet(<dynamic>[(-1), (-4179669), (-13733986), (-2051782), (-12300198)], hxMod(l_i__1, 5))}); } } } }
{ dynamic l_g__7 = 0;
dynamic l_g__8 = ((l_g == 'desert') ? 26 : 190);
while ((l_g__7 < l_g__8)) { dynamic l_i__2 = hxPost(l_g__7, l_g__7 = l_g__7 + 1);
dynamic l_x__1 = (hxField(this.V, 'x') + (hxField(this.V, 'w') * l_r()));
dynamic l_y__1 = (hxField(this.V, 'y') + (hxField(this.V, 'h') * l_r()));
if (!(this.nearP(l_x__1, l_y__1, 48) == true)) { l_tree(l_x__1, l_y__1, (3.2 + (l_r() * 3.6))); } } }
if ((l_g == 'sea')) { { dynamic l_len = ((l_tall == true) ? hxField(this.V, 'h') : hxField(this.V, 'w'));
dynamic l_fr = ((l_tall == true) ? hxField(this.V, 'y') : hxField(this.V, 'x'));
(this.coast = <dynamic>[((l_tall == true) ? (hxField(this.V, 'x') - 40) : l_fr), ((l_tall == true) ? l_fr : (hxField(this.V, 'y') - 40))]);
{ dynamic l_g__9 = 0;
while ((l_g__9 < 61)) { dynamic l_k__2 = hxPost(l_g__9, l_g__9 = l_g__9 + 1);
dynamic l_q__1 = (l_fr + ((l_len * l_k__2) / 60));
dynamic l_w = (((62 + (17 * HxMath.sin(((l_q__1 / 61) + hxField(this.f, 'goal'))))) + (8 * HxMath.sin((l_q__1 / 23)))) + (3 * HxMath.sin((l_q__1 / 9))));
HxArr.push(this.coast, ((l_tall == true) ? l_w : l_q__1));
HxArr.push(this.coast, ((l_tall == true) ? l_q__1 : l_w)); } }
HxArr.push(this.coast, ((l_tall == true) ? (hxField(this.V, 'x') - 40) : (l_fr + l_len)));
HxArr.push(this.coast, ((l_tall == true) ? (l_fr + l_len) : (hxField(this.V, 'y') - 40)));
this.sea();
this.p.stroke((-1277770606), 22);
this.sea();
this.p.stroke((-1057362), 15);
this.sea();
this.p.grad(false, ((l_tall == true) ? hxField(this.V, 'x') : 0), ((l_tall == true) ? 0 : hxField(this.V, 'y')), ((l_tall == true) ? 82 : 0), ((l_tall == true) ? 0 : 82), <dynamic>[(-15246208), (-13661013), (-11159100)], <dynamic>[0, 0.7, 1], false);
this.p.save();
this.sea();
this.p.clip(false);
{ { dynamic l_z_0 = 26.0;
dynamic l_z_1 = 0.12;
this.sea();
this.p.stroke(kg_U.al((-2033420), l_z_1), l_z_0); }
{ dynamic l_z_0__1 = 16.0;
dynamic l_z_1__1 = 0.18;
this.sea();
this.p.stroke(kg_U.al((-2033420), l_z_1__1), l_z_0__1); }
{ dynamic l_z_0__2 = 8.0;
dynamic l_z_1__2 = 0.28;
this.sea();
this.p.stroke(kg_U.al((-2033420), l_z_1__2), l_z_0__2); }
{ dynamic l_z_0__3 = 3.0;
dynamic l_z_1__3 = 0.7;
this.sea();
this.p.stroke(kg_U.al((-2033420), l_z_1__3), l_z_0__3); } }
this.p.restore(); } }
dynamic l_roofs = <dynamic>[(-3568789), (-4623526), (-2506080), (-5659492), (-1910586)];
dynamic l_road = ((l_snow == true) ? (-3945004) : ((l_g == 'desert') ? (-3295862) : (-2501691)));
dynamic l_spots = <dynamic>[<dynamic>[(hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.82)), (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.1))], <dynamic>[(hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.86)), (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.9))]];
if ((l_g != 'sea')) { HxArr.push(l_spots, <dynamic>[(hxField(this.V, 'x') + (hxField(this.V, 'w') * 0.14)), (hxField(this.V, 'y') + (hxField(this.V, 'h') * 0.9))]); }
{ dynamic l_g__10 = 0;
while ((l_g__10 < l_spots.length)) { dynamic l_o = hxGet(l_spots, l_g__10);
(l_g__10 = l_g__10 + 1);
dynamic l_an = (-.45 + (l_r() * 0.9));
dynamic l_co = HxMath.cos(l_an);
dynamic l_si = HxMath.sin(l_an);
dynamic l_cells = <dynamic>[];
{ dynamic l_g__11 = (-4);
while ((l_g__11 < 5)) { dynamic l_y__2 = hxPost(l_g__11, l_g__11 = l_g__11 + 1);
{ dynamic l_g__12 = (-4);
while ((l_g__12 < 5)) { dynamic l_x__2 = hxPost(l_g__12, l_g__12 = l_g__12 + 1);
dynamic l_d = kg_U.hyp(l_x__2, l_y__2);
dynamic l_px = (l_x__2 * 25.0);
dynamic l_py = (l_y__2 * 25.0);
if (((l_d > (2.3 + (l_r() * 2))) || (this.nearP(((hxGet(l_o, 0) + (l_px * l_co)) - (l_py * l_si)), ((hxGet(l_o, 1) + (l_px * l_si)) + (l_py * l_co)), 66) == true))) { continue; }
HxArr.push(l_cells, <dynamic>[l_px, l_py, l_d]); } } } }
this.p.save();
this.p.move(hxGet(l_o, 0), hxGet(l_o, 1));
this.p.turn(l_an);
{ dynamic l_g__13 = 0;
while ((l_g__13 < l_cells.length)) { dynamic l_q__2 = hxGet(l_cells, l_g__13);
(l_g__13 = l_g__13 + 1);
this.rr((hxGet(l_q__2, 0) - 14), (hxGet(l_q__2, 1) - 14), 28, 28, 4, l_road); } }
{ dynamic l_g__14 = 0;
while ((l_g__14 < l_cells.length)) { dynamic l_q__3 = hxGet(l_cells, l_g__14);
(l_g__14 = l_g__14 + 1);
dynamic l_park = (l_r() < 0.11);
dynamic l_big = ((hxGet(l_q__3, 2) < 1.6) && (l_r() < 0.5));
dynamic l_m = ((l_big == true) ? 1 : 2);
this.rr((hxGet(l_q__3, 0) - 10.5), (hxGet(l_q__3, 1) - 10.5), 21, 21, 3, ((l_snow == true) ? (-1182987) : ((l_g == 'desert') ? (-2243178) : ((l_park == true) ? (-5652602) : (-4340574)))));
if ((l_park == true)) { { { l_tree(((hxGet(l_q__3, 0) - 5) + (10 * hxMod(0, 2))), (hxGet(l_q__3, 1) - 5), 3.4);
l_tree(((hxGet(l_q__3, 0) - 5) + (10 * hxMod(1, 2))), (hxGet(l_q__3, 1) - 5), 3.4);
l_tree(((hxGet(l_q__3, 0) - 5) + (10 * hxMod(2, 2))), ((hxGet(l_q__3, 1) - 5) + 10), 3.4);
l_tree(((hxGet(l_q__3, 0) - 5) + (10 * hxMod(3, 2))), ((hxGet(l_q__3, 1) - 5) + 10), 3.4); }
continue; } }
{ dynamic l_g__15 = 0;
dynamic l_g__16 = (l_m * l_m);
while ((l_g__15 < l_g__16)) { dynamic l_j = hxPost(l_g__15, l_g__15 = l_g__15 + 1);
if ((!(l_big == true) && (l_r() < 0.2))) { continue; }
dynamic l_w__1 = ((l_big == true) ? (13 + (l_r() * 5)) : (6 + (l_r() * 2.4)));
dynamic l_h = ((l_big == true) ? (11 + (l_r() * 6)) : (6 + (l_r() * 2.4)));
dynamic l_mx = (hxGet(l_q__3, 0) + ((l_big == true) ? 0 : ((-5) + (10 * hxMod(l_j, 2)))));
dynamic l_my = (hxGet(l_q__3, 1) + ((l_big == true) ? 0 : ((-5) + (10 * (l_j >> 1)))));
this.rr(((l_mx - (l_w__1 / 2)) + ((l_big == true) ? 3.4 : 1.7)), ((l_my - (l_h / 2)) + ((l_big == true) ? 4 : 2)), l_w__1, l_h, 0, 1107296256);
this.rr((l_mx - (l_w__1 / 2)), (l_my - (l_h / 2)), l_w__1, l_h, 0, ((l_snow == true) ? (-987412) : hxGet(l_roofs, hxInt((l_r() * 5)))));
this.rr((l_mx - (l_w__1 / 2)), (l_my - (l_h / 2)), l_w__1, (l_h / 2), 0, 738197503);
if (((hxField(this.f, 'night') > 0) && (l_r() < 0.66))) { HxArr.push(this.late_, <String, dynamic>{'x': ((hxGet(l_o, 0) + (l_mx * l_co)) - (l_my * l_si)), 'y': ((hxGet(l_o, 1) + (l_mx * l_si)) + (l_my * l_co)), 'r': ((l_big == true) ? 9 : 5), 'c': 16766346}); } } } } }
this.p.restore(); } }
dynamic l_lit = kg_U.al(hxGet(l_C, 1), 0.9);
{ dynamic l_g__17 = 0;
dynamic l_g__18 = this.S;
while ((l_g__17 < l_g__18.length)) { dynamic l_s__1 = hxGet(l_g__18, l_g__17);
(l_g__17 = l_g__17 + 1);
if ((hxField(l_s__1, 'pad') == true)) { this.a.disc(hxField(hxField(l_s__1, 'a'), 'x'), hxField(hxField(l_s__1, 'a'), 'y'), 35, l_lit); } else { { this.p.begin();
this.p.to(hxField(hxField(l_s__1, 'a'), 'x'), hxField(hxField(l_s__1, 'a'), 'y'));
this.p.line(hxField(hxField(l_s__1, 'b'), 'x'), hxField(hxField(l_s__1, 'b'), 'y'));
this.p.stroke(l_lit, 76); } } } }
this.rr((hxField(this.T, 'x') - 48), (hxField(this.T, 'y') - 48), (hxField(this.T, 'w') + 96), (hxField(this.T, 'h') + 96), 34, l_lit);
dynamic l_con = ((l_snow == true) ? (-5326658) : (-4606292));
dynamic l_ways = <dynamic>[];
{ dynamic l_g__19 = 0;
dynamic l_g__20 = this.S;
while ((l_g__19 < l_g__20.length)) { dynamic l_s__2 = hxGet(l_g__20, l_g__19);
(l_g__19 = l_g__19 + 1);
if (!(hxField(l_s__2, 'pad') == true)) { { { dynamic l_k__3 = 0.06;
dynamic l_q__4 = <String, dynamic>{'x': (hxField(hxField(l_s__2, 'a'), 'x') + ((hxField(hxField(l_s__2, 'b'), 'x') - hxField(hxField(l_s__2, 'a'), 'x')) * l_k__3)), 'y': (hxField(hxField(l_s__2, 'a'), 'y') + ((hxField(hxField(l_s__2, 'b'), 'y') - hxField(hxField(l_s__2, 'a'), 'y')) * l_k__3))};
HxArr.push(l_ways, <dynamic>[l_q__4, this.apron(l_q__4)]); }
{ dynamic l_k__4 = 0.5;
dynamic l_q__5 = <String, dynamic>{'x': (hxField(hxField(l_s__2, 'a'), 'x') + ((hxField(hxField(l_s__2, 'b'), 'x') - hxField(hxField(l_s__2, 'a'), 'x')) * l_k__4)), 'y': (hxField(hxField(l_s__2, 'a'), 'y') + ((hxField(hxField(l_s__2, 'b'), 'y') - hxField(hxField(l_s__2, 'a'), 'y')) * l_k__4))};
HxArr.push(l_ways, <dynamic>[l_q__5, this.apron(l_q__5)]); }
{ dynamic l_k__5 = 0.94;
dynamic l_q__6 = <String, dynamic>{'x': (hxField(hxField(l_s__2, 'a'), 'x') + ((hxField(hxField(l_s__2, 'b'), 'x') - hxField(hxField(l_s__2, 'a'), 'x')) * l_k__5)), 'y': (hxField(hxField(l_s__2, 'a'), 'y') + ((hxField(hxField(l_s__2, 'b'), 'y') - hxField(hxField(l_s__2, 'a'), 'y')) * l_k__5))};
HxArr.push(l_ways, <dynamic>[l_q__6, this.apron(l_q__6)]); } } } } }
dynamic l_lines; l_lines = (dynamic l_w__2, dynamic l_c) { dynamic l_g__21 = 0;
while ((l_g__21 < l_ways.length)) { dynamic l_q__7 = hxGet(l_ways, l_g__21);
(l_g__21 = l_g__21 + 1);
l_gthis.a.seg(hxField(hxGet(l_q__7, 0), 'x'), hxField(hxGet(l_q__7, 0), 'y'), hxField(hxGet(l_q__7, 1), 'x'), hxField(hxGet(l_q__7, 1), 'y'), l_c, l_w__2); } };
l_lines(15, 436207616);
l_lines(13, l_con);
this.rr((hxField(this.T, 'x') - 27), (hxField(this.T, 'y') - 27), (hxField(this.T, 'w') + 54), (hxField(this.T, 'h') + 54), 9, l_con);
{ dynamic l_g__22 = 0;
while ((l_g__22 < 26)) { dynamic l_p_ = hxPost(l_g__22, l_g__22 = l_g__22 + 1);
this.rr(((hxField(this.T, 'x') - 24) + (l_r() * (hxField(this.T, 'w') + 40))), ((hxField(this.T, 'y') - 24) + (l_r() * (hxField(this.T, 'h') + 40))), 10, 10, 1, 218103808); } }
l_lines(1.1, (-1722052));
this.a.edge((hxField(this.T, 'x') - 23), (hxField(this.T, 'y') - 23), (hxField(this.T, 'w') + 46), (hxField(this.T, 'h') + 46), 7, (-1722052), 1.1);
{ dynamic l_g__23 = 0;
dynamic l_g__24 = this.S;
while ((l_g__23 < l_g__24.length)) { dynamic l_s__3 = hxGet(l_g__24, l_g__23);
(l_g__23 = l_g__23 + 1);
if ((hxField(l_s__3, 'pad') == true)) { { this.a.disc(hxField(hxField(l_s__3, 'a'), 'x'), hxField(hxField(l_s__3, 'a'), 'y'), 23, (-7500923));
this.a.disc(hxField(hxField(l_s__3, 'a'), 'x'), hxField(hxField(l_s__3, 'a'), 'y'), 21, (-11183778));
this.a.ring(hxField(hxField(l_s__3, 'a'), 'x'), hxField(hxField(l_s__3, 'a'), 'y'), 17, (-218103809), 2.2);
this.a.seg((hxField(hxField(l_s__3, 'a'), 'x') - 5), (hxField(hxField(l_s__3, 'a'), 'y') - 8), (hxField(hxField(l_s__3, 'a'), 'x') - 5), (hxField(hxField(l_s__3, 'a'), 'y') + 8), (-218103809), 2.2);
this.a.seg((hxField(hxField(l_s__3, 'a'), 'x') + 5), (hxField(hxField(l_s__3, 'a'), 'y') - 8), (hxField(hxField(l_s__3, 'a'), 'x') + 5), (hxField(hxField(l_s__3, 'a'), 'y') + 8), (-218103809), 2.2);
this.a.seg((hxField(hxField(l_s__3, 'a'), 'x') - 5), hxField(hxField(l_s__3, 'a'), 'y'), (hxField(hxField(l_s__3, 'a'), 'x') + 5), hxField(hxField(l_s__3, 'a'), 'y'), (-218103809), 2.2);
{ dynamic l_g__25 = 0;
while ((l_g__25 < 12)) { dynamic l_i__3 = hxPost(l_g__25, l_g__25 = l_g__25 + 1);
HxArr.push(this.late_, <String, dynamic>{'x': (hxField(hxField(l_s__3, 'a'), 'x') + (HxMath.cos(((l_i__3 * 3.141592653589793) / 6)) * 22)), 'y': (hxField(hxField(l_s__3, 'a'), 'y') + (HxMath.sin(((l_i__3 * 3.141592653589793) / 6)) * 22)), 'r': 6, 'c': 10217727}); } } } } else { this.runway(l_s__3, l_r, l_snow); } } }
this.terminal(l_snow, l_tcx, l_tcy);
if ((hxField(this.f, 'night') > 0)) { { this.rr(hxField(this.V, 'x'), hxField(this.V, 'y'), hxField(this.V, 'w'), hxField(this.V, 'h'), 0, (-1391980500));
{ dynamic l_g__26 = 0;
dynamic l_g__27 = this.late_;
while ((l_g__26 < l_g__27.length)) { dynamic l_q__8 = hxGet(l_g__27, l_g__26);
(l_g__26 = l_g__26 + 1);
this.glowC(hxField(l_q__8, 'x'), hxField(l_q__8, 'y'), hxField(l_q__8, 'r'), (hxField(l_q__8, 'c') | (-872415232))); } } } } }
  dynamic sea() { this.p.begin();
this.p.to(hxGet(this.coast, 0), hxGet(this.coast, 1));
dynamic l_i = 2;
while ((l_i < this.coast.length)) { this.p.line(hxGet(this.coast, l_i), hxGet(this.coast, (l_i + 1)));
(l_i = (l_i + 2)); }
this.p.close(); }
  dynamic runway(dynamic l_s, dynamic l_r, dynamic l_snow) { dynamic l_w = ((hxField(l_s, 'small') == true) ? 17.0 : 25.0);
dynamic l_l = hxField(l_s, 'len');
this.p.save();
this.p.move(hxField(hxField(l_s, 'a'), 'x'), hxField(hxField(l_s, 'a'), 'y'));
this.p.turn(hxField(l_s, 'dir'));
this.rr((-10), (((-l_w) / 2) - 2), (l_l + 20), (l_w + 4), 2, (-7500923));
this.rr((-9), ((-l_w) / 2), (l_l + 18), l_w, 0, ((l_snow == true) ? (-10327440) : (-11841966)));
this.p.begin();
this.p.round((-9), ((-l_w) / 2), (l_l + 18), l_w, 0);
this.p.grad(false, 0, ((-l_w) / 2), 0, (l_w / 2), <dynamic>[402653183, 520093696], <dynamic>[0, 1], false);
{ dynamic l_g = 0;
while ((l_g < 26)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
this.rr(((((hxMod(l_i, 2) == 1) ? 0.1 : 0.74) * l_l) + ((l_r() * l_l) * 0.16)), (((-l_w) * 0.22) + ((l_r() * l_w) * 0.44)), (12 + (l_r() * 22)), 1.1, 0, kg_U.al((-16777216), (0.05 + (l_r() * 0.12)))); } }
{ { this.p.save();
dynamic l_m = ((hxField(l_s, 'small') == true) ? 4 : 6);
{ dynamic l_g__1 = 0;
dynamic l_g__2 = l_m;
while ((l_g__1 < l_g__2)) { dynamic l_i__1 = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
this.rr((-4), (((((-l_w) / 2) + 2.4) + (((l_w - 4.8) * (l_i__1 + 0.5)) / l_m)) - (((l_w - 4.8) / l_m) * 0.27)), 14, (((l_w - 4.8) / l_m) * 0.55), 0, (-218103809)); } }
if (!(hxField(l_s, 'small') == true)) { { this.rr(((l_l * 0.17) - 6), -6.5, 12, 3, 0, (-218103809));
this.rr(((l_l * 0.17) - 6), 3.5, 12, 3, 0, (-218103809)); } }
this.p.restore(); }
{ this.p.save();
{ this.p.move(l_l, 0);
this.p.turn(3.141592653589793); }
dynamic l_m__1 = ((hxField(l_s, 'small') == true) ? 4 : 6);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = l_m__1;
while ((l_g__3 < l_g__4)) { dynamic l_i__2 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
this.rr((-4), (((((-l_w) / 2) + 2.4) + (((l_w - 4.8) * (l_i__2 + 0.5)) / l_m__1)) - (((l_w - 4.8) / l_m__1) * 0.27)), 14, (((l_w - 4.8) / l_m__1) * 0.55), 0, (-218103809)); } }
if (!(hxField(l_s, 'small') == true)) { { this.rr(((l_l * 0.17) - 6), -6.5, 12, 3, 0, (-218103809));
this.rr(((l_l * 0.17) - 6), 3.5, 12, 3, 0, (-218103809)); } }
this.p.restore(); } }
dynamic l_x = 24.0;
while ((l_x < (l_l - 26))) { this.rr(l_x, -.8, 9, 1.6, 0, (-218103809));
(l_x = (l_x + 17)); }
this.p.restore();
dynamic l_ux = HxMath.cos(hxField(l_s, 'dir'));
dynamic l_uy = HxMath.sin(hxField(l_s, 'dir'));
dynamic l_vx = ((-l_uy) * ((l_w / 2) + 1.5));
dynamic l_vy = (l_ux * ((l_w / 2) + 1.5));
(l_x = (-6));
while ((l_x <= (l_l + 6))) { { { dynamic l_k = 1;
HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'a'), 'x') + (l_ux * l_x)) + (l_vx * l_k)), 'y': ((hxField(hxField(l_s, 'a'), 'y') + (l_uy * l_x)) + (l_vy * l_k)), 'r': 6, 'c': 16773314}); }
{ dynamic l_k__1 = (-1);
HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'a'), 'x') + (l_ux * l_x)) + (l_vx * l_k__1)), 'y': ((hxField(hxField(l_s, 'a'), 'y') + (l_uy * l_x)) + (l_vy * l_k__1)), 'r': 6, 'c': 16773314}); } }
(l_x = (l_x + 13)); }
{ { HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'a'), 'x') - (l_ux * 9)) + ((l_vx * (-1)) * 0.7)), 'y': ((hxField(hxField(l_s, 'a'), 'y') - (l_uy * 9)) + ((l_vy * (-1)) * 0.7)), 'r': 8, 'c': 7139471});
HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'b'), 'x') + (l_ux * 9)) + ((l_vx * (-1)) * 0.7)), 'y': ((hxField(hxField(l_s, 'b'), 'y') + (l_uy * 9)) + ((l_vy * (-1)) * 0.7)), 'r': 8, 'c': 7139471}); }
{ HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'a'), 'x') - (l_ux * 9)) + ((l_vx * 0) * 0.7)), 'y': ((hxField(hxField(l_s, 'a'), 'y') - (l_uy * 9)) + ((l_vy * 0) * 0.7)), 'r': 8, 'c': 7139471});
HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'b'), 'x') + (l_ux * 9)) + ((l_vx * 0) * 0.7)), 'y': ((hxField(hxField(l_s, 'b'), 'y') + (l_uy * 9)) + ((l_vy * 0) * 0.7)), 'r': 8, 'c': 7139471}); }
{ HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'a'), 'x') - (l_ux * 9)) + (l_vx * 0.7)), 'y': ((hxField(hxField(l_s, 'a'), 'y') - (l_uy * 9)) + (l_vy * 0.7)), 'r': 8, 'c': 7139471});
HxArr.push(this.late_, <String, dynamic>{'x': ((hxField(hxField(l_s, 'b'), 'x') + (l_ux * 9)) + (l_vx * 0.7)), 'y': ((hxField(hxField(l_s, 'b'), 'y') + (l_uy * 9)) + (l_vy * 0.7)), 'r': 8, 'c': 7139471}); } } }
  dynamic terminal(dynamic l_snow, dynamic l_tcx, dynamic l_tcy) { dynamic l_w = (hxField(this.T, 'w') > hxField(this.T, 'h'));
dynamic l_k = 14.0;
dynamic l_L = ((l_w == true) ? hxField(this.T, 'w') : hxField(this.T, 'h'));
this.rr((hxField(this.T, 'x') + 6), (hxField(this.T, 'y') + 8), hxField(this.T, 'w'), hxField(this.T, 'h'), 8, 1291845632);
while ((l_k < (l_L - 8))) { if ((l_w == true)) { { this.rr((hxField(this.T, 'x') + l_k), (hxField(this.T, 'y') - 9), 4, 10, 0, (-2630950));
this.rr((hxField(this.T, 'x') + l_k), ((hxField(this.T, 'y') + hxField(this.T, 'h')) - 1), 4, 10, 0, (-2630950)); } } else { { this.rr((hxField(this.T, 'x') - 9), (hxField(this.T, 'y') + l_k), 10, 4, 0, (-2630950));
this.rr(((hxField(this.T, 'x') + hxField(this.T, 'w')) - 1), (hxField(this.T, 'y') + l_k), 10, 4, 0, (-2630950)); } }
(l_k = (l_k + 26)); }
this.p.begin();
this.p.round(hxField(this.T, 'x'), hxField(this.T, 'y'), hxField(this.T, 'w'), hxField(this.T, 'h'), 8);
this.p.grad(false, hxField(this.T, 'x'), hxField(this.T, 'y'), ((l_w == true) ? hxField(this.T, 'x') : (hxField(this.T, 'x') + hxField(this.T, 'w'))), ((l_w == true) ? (hxField(this.T, 'y') + hxField(this.T, 'h')) : hxField(this.T, 'y')), <dynamic>[((l_snow == true) ? (-1) : (-592916)), ((l_snow == true) ? (-3943974) : (-4669244))], <dynamic>[0, 1], false);
this.p.begin();
(l_k = 9);
while ((l_k < (l_L - 4))) { if ((l_w == true)) { { this.p.to((hxField(this.T, 'x') + l_k), (hxField(this.T, 'y') + 1));
this.p.line((hxField(this.T, 'x') + l_k), ((hxField(this.T, 'y') + hxField(this.T, 'h')) - 1)); } } else { { this.p.to((hxField(this.T, 'x') + 1), (hxField(this.T, 'y') + l_k));
this.p.line(((hxField(this.T, 'x') + hxField(this.T, 'w')) - 1), (hxField(this.T, 'y') + l_k)); } }
(l_k = (l_k + 9)); }
this.p.stroke(859852896, 1.2);
if ((l_w == true)) { { this.rr((hxField(this.T, 'x') + 8), (l_tcy - 3.4), (hxField(this.T, 'w') - 16), 6.8, 3, (-9456692));
this.rr((hxField(this.T, 'x') + 10), (l_tcy - 2.6), (hxField(this.T, 'w') - 20), 1.6, 0, 1946157055); } } else { { this.rr((l_tcx - 3.4), (hxField(this.T, 'y') + 8), 6.8, (hxField(this.T, 'h') - 16), 3, (-9456692));
this.rr((l_tcx - 2.6), (hxField(this.T, 'y') + 10), 1.6, (hxField(this.T, 'h') - 20), 0, 1946157055); } }
dynamic l_qx = ((l_w == true) ? ((hxField(this.T, 'x') + hxField(this.T, 'w')) - 15) : ((hxField(this.T, 'x') + hxField(this.T, 'w')) - 11));
dynamic l_qy = ((l_w == true) ? (hxField(this.T, 'y') + 11) : (hxField(this.T, 'y') + 15));
this.a.disc((l_qx + 7), (l_qy + 10), 9.5, 1375731712);
this.a.disc(l_qx, l_qy, 9.5, (-1446676));
this.a.disc(l_qx, l_qy, 7.4, (-13734004));
this.a.disc((l_qx - 2), (l_qy - 2), 3.2, 1509949439);
this.a.disc(l_qx, l_qy, 4.2, (-526350));
(l_k = 10);
while ((l_k < l_L)) { HxArr.push(this.late_, <String, dynamic>{'x': ((l_w == true) ? (hxField(this.T, 'x') + l_k) : l_tcx), 'y': ((l_w == true) ? l_tcy : (hxField(this.T, 'y') + l_k)), 'r': 14, 'c': 16768928});
(l_k = (l_k + 14)); }
HxArr.push(this.late_, <String, dynamic>{'x': l_qx, 'y': l_qy, 'r': 16, 'c': 10217727}); }
  dynamic outline(dynamic l_s) { this.p.begin();
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(l_s, 'l');
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
this.p.to(hxGet(l_q, 0), hxGet(l_q, 1));
dynamic l_i = 2;
while ((l_i < l_q.length)) { this.p.line(hxGet(l_q, l_i), hxGet(l_q, (l_i + 1)));
(l_i = (l_i + 2)); }
this.p.close(); } } }
  dynamic plane(dynamic l_m, dynamic l_night) { dynamic l_gthis = this;
dynamic l_s = this.shape(hxGet(hxGet(kg_Tower.LOOK, l_m.kind), l_m.look));
dynamic l_z = hxGet(kg_Tower.SIZE, l_m.kind);
dynamic l_h = l_m.high;
dynamic l_k = ((l_z / hxField(l_s, 'big')) * (0.86 + (0.14 * l_h)));
dynamic l_o = l_m.shown;
dynamic l_ux = HxMath.cos(l_m.nose);
dynamic l_uy = HxMath.sin(l_m.nose);
dynamic l_sm = ((l_m.kind == 0) || (l_m.kind == 3));
dynamic l_at; l_at = (dynamic l_x, dynamic l_y) { l_gthis.p.save();
l_gthis.p.move(l_x, l_y);
l_gthis.p.turn((l_m.nose + 1.57079632679489656));
l_gthis.p.scale((l_k * (1 - (0.1 * HxMath.abs(l_m.bank)))), l_k); };
l_at(((l_m.x + (14 * l_h)) + 1.5), ((l_m.y + (20 * l_h)) + 2));
this.outline(l_s);
this.p.fill(kg_U.al((-16248808), ((0.34 - (0.1 * l_h)) * l_o)), false);
this.p.restore();
if (((l_m.trail.length > 2) && !(l_sm == true))) { { dynamic l_g = 1;
dynamic l_g__1 = l_m.trail.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
this.a.seg(hxField(hxGet(l_m.trail, (l_i - 1)), 'x'), hxField(hxGet(l_m.trail, (l_i - 1)), 'y'), hxField(hxGet(l_m.trail, l_i), 'x'), hxField(hxGet(l_m.trail, l_i), 'y'), kg_U.al((-1), ((((l_o * 0.22) * l_i) / l_m.trail.length) * l_h)), (5.5 - ((3 * l_i) / l_m.trail.length))); } } }
l_at(l_m.x, l_m.y);
this.p.alpha(l_o);
this.outline(l_s);
this.p.stroke((-1088673742), (2.4 / l_k));
this.outline(l_s);
this.p.grad(false, hxField(l_s, 'x0'), 0, hxField(l_s, 'x1'), 0, <dynamic>[(-1), (-789002), (-2301210), (-4602676)], <dynamic>[0, 0.47, 0.53, 1], false);
this.p.save();
this.outline(l_s);
this.p.clip(false);
dynamic l_c = ((l_m.medic > 0) ? (-2738645) : hxGet(kg_Tower.LIV, l_m.col));
if ((l_sm == true)) { this.rr((hxField(l_s, 'cx') - (hxField(l_s, 'w') * 0.06)), hxField(l_s, 'y0'), (hxField(l_s, 'w') * 0.12), hxField(l_s, 'h'), 0, l_c); } else { { this.rr(hxField(l_s, 'x0'), (hxField(l_s, 'y1') - (hxField(l_s, 'h') * 0.2)), hxField(l_s, 'w'), (hxField(l_s, 'h') * 0.2), 0, l_c);
this.rr(hxField(l_s, 'x0'), hxField(l_s, 'y0'), (hxField(l_s, 'w') * 0.05), hxField(l_s, 'h'), 0, l_c);
this.rr((hxField(l_s, 'x1') - (hxField(l_s, 'w') * 0.05)), hxField(l_s, 'y0'), (hxField(l_s, 'w') * 0.05), hxField(l_s, 'h'), 0, l_c);
this.rr((hxField(l_s, 'cx') - (hxField(l_s, 'w') * 0.03)), (hxField(l_s, 'y0') + (hxField(l_s, 'h') * 0.035)), (hxField(l_s, 'w') * 0.06), (hxField(l_s, 'h') * 0.025), 0, (-1088537520)); } }
this.p.restore();
if ((l_m.kind == 3)) { { dynamic l_hy = (hxField(l_s, 'y0') + (hxField(l_s, 'h') * 0.36));
dynamic l_l = (hxField(l_s, 'h') * 0.52);
this.a.disc(hxField(l_s, 'cx'), l_hy, l_l, 738197503);
{ { dynamic l_b = (l_m.age * 19);
this.a.seg(hxField(l_s, 'cx'), l_hy, (hxField(l_s, 'cx') + (HxMath.cos(l_b) * l_l)), (l_hy + (HxMath.sin(l_b) * l_l)), (-870504915), (1.8 / l_k)); }
{ dynamic l_b__1 = ((l_m.age * 19) + 1.57079632679489656);
this.a.seg(hxField(l_s, 'cx'), l_hy, (hxField(l_s, 'cx') + (HxMath.cos(l_b__1) * l_l)), (l_hy + (HxMath.sin(l_b__1) * l_l)), (-870504915), (1.8 / l_k)); }
{ dynamic l_b__2 = ((l_m.age * 19) + 3.14159265358979312);
this.a.seg(hxField(l_s, 'cx'), l_hy, (hxField(l_s, 'cx') + (HxMath.cos(l_b__2) * l_l)), (l_hy + (HxMath.sin(l_b__2) * l_l)), (-870504915), (1.8 / l_k)); }
{ dynamic l_b__3 = ((l_m.age * 19) + 4.71238898038469);
this.a.seg(hxField(l_s, 'cx'), l_hy, (hxField(l_s, 'cx') + (HxMath.cos(l_b__3) * l_l)), (l_hy + (HxMath.sin(l_b__3) * l_l)), (-870504915), (1.8 / l_k)); } } } }
this.p.restore();
if ((l_m.medic > 0)) { { this.a.disc(l_m.x, l_m.y, 7, (-1));
this.rr((l_m.x - 1.7), (l_m.y - 5), 3.4, 10, 0, (-2738645));
this.rr((l_m.x - 5), (l_m.y - 1.7), 10, 3.4, 0, (-2738645)); } }
dynamic l_lamp; l_lamp = (dynamic l_x__1, dynamic l_y__1, dynamic l_c__1, dynamic l_q) { l_gthis.glowC(l_x__1, l_y__1, l_q, kg_U.al(l_c__1, l_o)); };
if ((l_night == true)) { { if (((l_h > 0) || (l_m.state == 'take'))) { { dynamic l_bx = (l_m.x + ((l_ux * l_z) * 0.5));
dynamic l_by = (l_m.y + ((l_uy * l_z) * 0.5));
this.p.begin();
this.p.to(l_bx, l_by);
this.p.arc(l_bx, l_by, 80, 80, (l_m.nose - 0.28), (l_m.nose + 0.28));
this.p.close();
this.p.grad(true, l_bx, l_by, 80, 0, <dynamic>[1476392141, 16774349], <dynamic>[0, 1], false); } }
l_lamp((l_m.x - ((l_uy * l_z) * 0.44)), (l_m.y + ((l_ux * l_z) * 0.44)), (-11141240), 6);
l_lamp((l_m.x + ((l_uy * l_z) * 0.44)), (l_m.y - ((l_ux * l_z) * 0.44)), (-42422), 6);
l_lamp((l_m.x + ((l_ux * l_z) * 0.5)), (l_m.y + ((l_uy * l_z) * 0.5)), (-3127), 13); } }
if (((hxMod((l_m.age * 1.4), 1) < 0.14) && (l_h > 0))) { l_lamp((l_m.x - ((l_ux * l_z) * 0.42)), (l_m.y - ((l_uy * l_z) * 0.42)), (-1), ((l_night == true) ? 10 : 7)); } }
  dynamic cloud(dynamic l_x, dynamic l_y, dynamic l_r, dynamic l_seed, dynamic l_c, dynamic l_o) { dynamic l_g = 0;
while ((l_g < 7)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_q = ((l_i * 2.4) + l_seed);
dynamic l_s = (l_r * (0.62 + (0.2 * HxMath.sin(((l_i * 1.7) + l_seed)))));
this.glowC((l_x + ((HxMath.cos(l_q) * l_r) * 0.62)), (l_y + ((HxMath.sin(l_q) * l_r) * 0.34)), l_s, kg_U.al(l_c, l_o)); } }
  dynamic view(dynamic l_w, dynamic l_h) { dynamic l_ky = hxAdd(hxAdd(hxAdd(hxAdd(this.n, ':'), hxInt(l_w)), 'x'), hxInt(l_h));
if ((this.painted != l_ky)) { { (this.painted = l_ky);
this.view0();
this.p.drop('tower');
this.p.layer('tower', HxMath.ceil(l_w), HxMath.ceil(l_h));
this.p.scale(this.sc, this.sc);
this.p.move((-hxField(this.V, 'x')), (-hxField(this.V, 'y')));
this.ground(false);
this.p.layerEnd(); } }
this.p.img('tower', 0, 0, this.p.imgW('tower'), this.p.imgH('tower'), 0, 0, HxMath.ceil(l_w), HxMath.ceil(l_h));
dynamic l_t = this.tm;
this.p.save();
if ((this.shk > 0)) { this.p.move(((HxMath.sin((l_t * 90)) * 12) * this.shk), ((HxMath.cos((l_t * 77)) * 8) * this.shk)); }
this.p.scale(this.sc, this.sc);
this.p.move((-hxField(this.V, 'x')), (-hxField(this.V, 'y')));
if ((hxField(this.f, 'ground') == 'sea')) { { dynamic l_tall = (hxField(this.V, 'h') >= hxField(this.V, 'w'));
{ dynamic l_g = 0;
dynamic l_g__1 = this.glints;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_o = HxMath.sin(((l_t * 1.3) + hxGet(l_q, 2)));
if ((l_o < 0.1)) { continue; }
dynamic l_x = ((l_tall == true) ? (hxField(this.V, 'x') + (hxGet(l_q, 0) * (50 - hxField(this.V, 'x')))) : (hxField(this.V, 'x') + (hxGet(l_q, 0) * hxField(this.V, 'w'))));
dynamic l_y = ((l_tall == true) ? (hxField(this.V, 'y') + (hxGet(l_q, 1) * hxField(this.V, 'h'))) : (hxField(this.V, 'y') + (hxGet(l_q, 1) * (50 - hxField(this.V, 'y')))));
this.p.begin();
this.p.to(l_x, l_y);
this.p.quad((l_x + 4), (l_y - 2), (l_x + 8), l_y);
this.p.stroke(kg_U.al((-1), ((0.55 * l_o) * ((hxField(this.f, 'night') > 0) ? 0.25 : 0.6))), 1.2); } } } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = this.cars;
while ((l_g__2 < l_g__3.length)) { dynamic l_q__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
dynamic l_o__1 = hxMod((hxMod((hxField(l_q__1, 'at') + ((hxField(l_q__1, 'v') * l_t) * 0.5)), 1) + 1), 1);
if ((hxField(this.V, 'h') >= hxField(this.V, 'w'))) { { this.rr((hxField(l_q__1, 'far') - 1.6), (hxField(this.V, 'y') + (l_o__1 * hxField(this.V, 'h'))), 3.2, 6, 0, hxField(l_q__1, 'c'));
if ((hxField(this.f, 'night') > 0)) { this.rr((hxField(l_q__1, 'far') - 1.4), ((hxField(this.V, 'y') + (l_o__1 * hxField(this.V, 'h'))) + ((hxField(l_q__1, 'v') > 0) ? 6 : -1.5)), 2.8, 1.5, 0, (-855641922)); } } } else { { this.rr((hxField(this.V, 'x') + (l_o__1 * hxField(this.V, 'w'))), (hxField(l_q__1, 'far') - 1.6), 6, 3.2, 0, hxField(l_q__1, 'c'));
if ((hxField(this.f, 'night') > 0)) { this.rr(((hxField(this.V, 'x') + (l_o__1 * hxField(this.V, 'w'))) + ((hxField(l_q__1, 'v') > 0) ? 6 : -1.5)), (hxField(l_q__1, 'far') - 1.4), 1.5, 2.8, 0, (-855641922)); } } } } }
if ((hxField(this.f, 'wind') > 0)) { { dynamic l_g__4 = 0;
dynamic l_g__5 = this.S;
while ((l_g__4 < l_g__5.length)) { dynamic l_s = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_o__2 = this.openEnd(l_s);
if ((l_o__2 == 0)) { continue; }
dynamic l_A = ((l_o__2 < 0) ? hxField(l_s, 'b') : hxField(l_s, 'a'));
dynamic l_Z = ((l_o__2 < 0) ? hxField(l_s, 'a') : hxField(l_s, 'b'));
dynamic l_d = (hxField(l_s, 'dir') + ((l_o__2 < 0) ? 3.141592653589793 : 0));
dynamic l_q__2 = (((hxField(l_s, 'small') == true) ? 17 : 25) / 2);
this.p.save();
this.p.move(hxField(l_A, 'x'), hxField(l_A, 'y'));
this.p.turn(l_d);
{ { this.p.begin();
this.p.to((-27), (-6));
this.p.line((-22), 0);
this.p.line((-27), 6);
this.p.stroke(kg_U.al((-9637745), (0.35 + (0.6 * kg_U.max(0, HxMath.sin((l_t * 5)))))), 3); }
{ this.p.begin();
this.p.to((-37), (-6));
this.p.line((-32), 0);
this.p.line((-37), 6);
this.p.stroke(kg_U.al((-9637745), (0.35 + (0.6 * kg_U.max(0, HxMath.sin(((l_t * 5) + 1.1)))))), 3); }
{ this.p.begin();
this.p.to((-47), (-6));
this.p.line((-42), 0);
this.p.line((-47), 6);
this.p.stroke(kg_U.al((-9637745), (0.35 + (0.6 * kg_U.max(0, HxMath.sin(((l_t * 5) + 2.2)))))), 3); } }
this.p.restore();
this.p.save();
this.p.move(hxField(l_Z, 'x'), hxField(l_Z, 'y'));
this.p.turn(l_d);
this.a.seg(12, (-l_q__2), 12, l_q__2, (-638558131), 3);
this.p.restore(); } } }
if ((this.held != null)) { { dynamic l_g__6 = 0;
dynamic l_g__7 = this.S;
while ((l_g__6 < l_g__7.length)) { dynamic l_s__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if ((this.takes(l_s__1, this.held.kind) == true)) { { dynamic l_o__3 = this.openEnd(l_s__1);
{ dynamic l_g__8 = 0;
dynamic l_g__9 = ((hxField(l_s__1, 'pad') == true) ? <dynamic>[hxField(l_s__1, 'a')] : ((l_o__3 != 0) ? <dynamic>[((l_o__3 < 0) ? hxField(l_s__1, 'b') : hxField(l_s__1, 'a'))] : <dynamic>[hxField(l_s__1, 'a'), hxField(l_s__1, 'b')]));
while ((l_g__8 < l_g__9.length)) { dynamic l_e = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
this.a.ring(hxField(l_e, 'x'), hxField(l_e, 'y'), ((hxField(l_s__1, 'pad') == true) ? 27 : 22), kg_U.al((-8589146), (0.5 + (0.35 * HxMath.sin((l_t * 6))))), 3); } } } } } } }
{ dynamic l_g__10 = 0;
dynamic l_g__11 = this.planes;
while ((l_g__10 < l_g__11.length)) { dynamic l_m = hxGet(l_g__11, l_g__10);
(l_g__10 = l_g__10 + 1);
if (((l_m.way.length > 0) && (l_m.state == 'air'))) { { this.p.begin();
this.p.to(l_m.x, l_m.y);
{ dynamic l_g__12 = 0;
dynamic l_g__13 = l_m.way;
while ((l_g__12 < l_g__13.length)) { dynamic l_q__3 = hxGet(l_g__13, l_g__12);
(l_g__12 = l_g__12 + 1);
this.p.line(hxField(l_q__3, 'x'), hxField(l_q__3, 'y')); } }
this.p.stroke(1376786464, 5);
dynamic l_c = ((l_m.to != null) ? (-7539280) : ((l_m == this.held) ? (-1) : (-5720)));
dynamic l_ox = l_m.x;
dynamic l_oy = l_m.y;
dynamic l_ph = (12 - hxMod((l_t * 16), 12));
this.p.begin();
{ dynamic l_g__14 = 0;
dynamic l_g__15 = l_m.way;
while ((l_g__14 < l_g__15.length)) { dynamic l_q__4 = hxGet(l_g__15, l_g__14);
(l_g__14 = l_g__14 + 1);
dynamic l_l = kg_U.hyp((hxField(l_q__4, 'x') - l_ox), (hxField(l_q__4, 'y') - l_oy));
dynamic l_u = (-l_ph);
while ((l_u < l_l)) { dynamic l_b = kg_U.max(0, l_u);
dynamic l_e__1 = kg_U.min(l_l, (l_u + 6));
if ((l_e__1 > l_b)) { { this.p.to((l_ox + (((hxField(l_q__4, 'x') - l_ox) * l_b) / l_l)), (l_oy + (((hxField(l_q__4, 'y') - l_oy) * l_b) / l_l)));
this.p.line((l_ox + (((hxField(l_q__4, 'x') - l_ox) * l_e__1) / l_l)), (l_oy + (((hxField(l_q__4, 'y') - l_oy) * l_e__1) / l_l))); } }
(l_u = (l_u + 12)); }
(l_ph = hxMod((l_l + l_ph), 12));
(l_ox = hxField(l_q__4, 'x'));
(l_oy = hxField(l_q__4, 'y')); } }
this.p.stroke(l_c, 2.6); } } } }
{ dynamic l_g__16 = 0;
dynamic l_g__17 = this.puffs;
while ((l_g__16 < l_g__17.length)) { dynamic l_q__5 = hxGet(l_g__17, l_g__16);
(l_g__16 = l_g__16 + 1);
dynamic l_k = (hxField(l_q__5, 't') / hxField(l_q__5, 'life'));
if ((l_k < 1)) { this.glowC(hxField(l_q__5, 'x'), hxField(l_q__5, 'y'), (3 + (hxField(l_q__5, 'r') * l_k)), kg_U.al((-1), (0.6 * (1 - l_k)))); } } }
dynamic l_l__1 = HxArr.copy(this.planes);
HxArr.sort(l_l__1, (dynamic l_a, dynamic l_b__1) { if ((l_a.high < l_b__1.high)) { return (-1); } else { if ((l_a.high > l_b__1.high)) { return 1; } else { return 0; } } });
{ dynamic l_g__18 = 0;
while ((l_g__18 < l_l__1.length)) { dynamic l_m__1 = hxGet(l_l__1, l_g__18);
(l_g__18 = l_g__18 + 1);
dynamic l_z = hxGet(kg_Tower.SIZE, l_m__1.kind);
if ((l_m__1.warn == true)) { { dynamic l_o__4 = (0.5 + (0.4 * HxMath.sin((l_t * 11))));
this.a.disc(l_m__1.x, l_m__1.y, (l_z * 0.72), kg_U.al((-38339), (0.25 * l_o__4)));
this.a.ring(l_m__1.x, l_m__1.y, (l_z * 0.72), kg_U.al((-38339), l_o__4), 2.6); } }
if ((l_m__1.state == 'hold')) { { dynamic l_r = hxMod((l_t * 0.8), 1);
this.a.ring(l_m__1.x, l_m__1.y, ((l_z * 0.5) + (16 * l_r)), kg_U.al((-11699), (1 - l_r)), 3); } }
if ((l_m__1.medic > 0)) { { dynamic l_k__1 = (l_m__1.medic / l_m__1.full);
this.a.ring(l_m__1.x, l_m__1.y, (l_z * 0.68), 1509949439, 4);
this.p.begin();
this.p.arc(l_m__1.x, l_m__1.y, (l_z * 0.68), (l_z * 0.68), -1.57079632679489656, (-1.57079632679489656 + ((6.283185307179586 * l_k__1) * 0.999)));
this.p.stroke(((l_k__1 > 0.35) ? (-8589146) : (-38339)), 4); } }
this.plane(l_m__1, (hxField(this.f, 'night') > 0)); } }
if ((this.met != null)) { this.a.ring(((hxGet(this.met, 0).x + hxGet(this.met, 1).x) / 2), ((hxGet(this.met, 0).y + hxGet(this.met, 1).y) / 2), 48, (-38339), 4); }
{ dynamic l_g__19 = 0;
dynamic l_g__20 = this.storms.length;
while ((l_g__19 < l_g__20)) { dynamic l_i = hxPost(l_g__19, l_g__19 = l_g__19 + 1);
dynamic l_s__2 = hxGet(this.storms, l_i);
this.cloud((hxField(l_s__2, 'x') + 10), (hxField(l_s__2, 'y') + 18), 44, l_i, (-16117730), 0.35);
this.cloud(hxField(l_s__2, 'x'), hxField(l_s__2, 'y'), 48, l_i, (-12958637), 0.95);
if ((hxMod((l_t + (l_i * 2.3)), 5) < 0.13)) { this.cloud(hxField(l_s__2, 'x'), hxField(l_s__2, 'y'), 32, (l_i + 3), (-724792), 0.85); } } }
if ((hxField(this.f, 'night') == 0)) { { { dynamic l_q__6 = hxGet(this.clouds, 0);
this.cloud((hxField(l_q__6, 'x') + 34), (hxField(l_q__6, 'y') + 50), hxField(l_q__6, 'r'), 0, (-15456206), 0.07);
this.cloud(hxField(l_q__6, 'x'), hxField(l_q__6, 'y'), hxField(l_q__6, 'r'), 0, (-1), ((hxField(this.f, 'rain') > 0) ? 0.26 : 0.17)); }
{ dynamic l_q__7 = hxGet(this.clouds, 1);
this.cloud((hxField(l_q__7, 'x') + 34), (hxField(l_q__7, 'y') + 50), hxField(l_q__7, 'r'), 1, (-15456206), 0.07);
this.cloud(hxField(l_q__7, 'x'), hxField(l_q__7, 'y'), hxField(l_q__7, 'r'), 1, (-1), ((hxField(this.f, 'rain') > 0) ? 0.26 : 0.17)); }
{ dynamic l_q__8 = hxGet(this.clouds, 2);
this.cloud((hxField(l_q__8, 'x') + 34), (hxField(l_q__8, 'y') + 50), hxField(l_q__8, 'r'), 2, (-15456206), 0.07);
this.cloud(hxField(l_q__8, 'x'), hxField(l_q__8, 'y'), hxField(l_q__8, 'r'), 2, (-1), ((hxField(this.f, 'rain') > 0) ? 0.26 : 0.17)); }
{ dynamic l_q__9 = hxGet(this.clouds, 3);
this.cloud((hxField(l_q__9, 'x') + 34), (hxField(l_q__9, 'y') + 50), hxField(l_q__9, 'r'), 3, (-15456206), 0.07);
this.cloud(hxField(l_q__9, 'x'), hxField(l_q__9, 'y'), hxField(l_q__9, 'r'), 3, (-1), ((hxField(this.f, 'rain') > 0) ? 0.26 : 0.17)); } } }
if ((hxField(this.f, 'aurora') > 0)) { { dynamic l_g__21 = 0;
while ((l_g__21 < 3)) { dynamic l_i__1 = hxPost(l_g__21, l_g__21 = l_g__21 + 1);
dynamic l_yy = (hxField(this.V, 'y') + (hxField(this.V, 'h') * (0.1 + (0.13 * l_i__1))));
this.p.begin();
this.p.to(hxField(this.V, 'x'), l_yy);
{ dynamic l_g__22 = 0;
while ((l_g__22 < 21)) { dynamic l_x__1 = hxPost(l_g__22, l_g__22 = l_g__22 + 1);
this.p.line((hxField(this.V, 'x') + ((hxField(this.V, 'w') * l_x__1) / 20)), ((l_yy - 40) + (HxMath.sin((((l_x__1 * 0.7) + (l_t * 0.4)) + l_i__1)) * 22))); } }
{ dynamic l_g__23 = 0;
while ((l_g__23 < 21)) { dynamic l_k__2 = hxPost(l_g__23, l_g__23 = l_g__23 + 1);
dynamic l_x__2 = (20 - l_k__2);
this.p.line((hxField(this.V, 'x') + ((hxField(this.V, 'w') * l_x__2) / 20)), ((l_yy + 50) + (HxMath.sin((((l_x__2 * 0.6) + (l_t * 0.33)) + l_i__1)) * 22))); } }
this.p.close();
this.p.grad(false, 0, (l_yy - 50), 0, (l_yy + 60), <dynamic>[3988630, ((hxMod(l_i__1, 2) == 1) ? 811240683 : 877063072), 3988630], <dynamic>[0, 0.5, 1], false); } } }
if (((hxField(this.f, 'rain') > 0) || (hxField(this.f, 'storms') > 0))) { { this.p.begin();
{ dynamic l_g__24 = 0;
while ((l_g__24 < 90)) { dynamic l_i__2 = hxPost(l_g__24, l_g__24 = l_g__24 + 1);
dynamic l_x__3 = (hxField(this.V, 'x') + hxMod(((l_i__2 * 97.3) + (l_t * 90)), hxField(this.V, 'w')));
dynamic l_y__1 = (hxField(this.V, 'y') + hxMod(((l_i__2 * 53.7) + (l_t * 620)), hxField(this.V, 'h')));
this.p.to(l_x__3, l_y__1);
this.p.line((l_x__3 + 2.4), (l_y__1 + 13)); } }
this.p.stroke(1389552884, 1); } }
if ((hxField(this.f, 'ground') == 'snow')) { { this.p.begin();
{ dynamic l_g__25 = 0;
while ((l_g__25 < 70)) { dynamic l_i__3 = hxPost(l_g__25, l_g__25 = l_g__25 + 1);
dynamic l_x__4 = (hxField(this.V, 'x') + hxMod((hxMod((((l_i__3 * 71.9) + (HxMath.sin(((l_t * 0.7) + l_i__3)) * 16)) + (l_t * 9)), hxField(this.V, 'w')) + hxField(this.V, 'w')), hxField(this.V, 'w')));
dynamic l_y__2 = (hxField(this.V, 'y') + hxMod(((l_i__3 * 41.3) + (l_t * (22 + (hxMod(l_i__3, 5) * 7)))), hxField(this.V, 'h')));
dynamic l_r__1 = (1 + (hxMod(l_i__3, 3) * 0.5));
this.p.round(l_x__4, l_y__2, (l_r__1 * 2), (l_r__1 * 2), l_r__1); } }
this.p.fill((-637534209), false); } }
{ dynamic l_g__26 = 0;
dynamic l_g__27 = this.coming;
while ((l_g__26 < l_g__27.length)) { dynamic l_m__2 = hxGet(l_g__27, l_g__26);
(l_g__26 = l_g__26 + 1);
dynamic l_o__5 = (0.55 + (0.45 * HxMath.sin((l_m__2.wait * 9))));
dynamic l_ux = HxMath.cos(l_m__2.course);
dynamic l_uy = HxMath.sin(l_m__2.course);
dynamic l_x__5 = kg_U.clamp((l_m__2.x + (l_ux * 20)), (hxField(this.V, 'x') + 14), ((hxField(this.V, 'x') + hxField(this.V, 'w')) - 14));
dynamic l_y__3 = kg_U.clamp((l_m__2.y + (l_uy * 20)), (hxField(this.V, 'y') + 14), ((hxField(this.V, 'y') + hxField(this.V, 'h')) - 14));
this.a.poly(<dynamic>[(l_x__5 + (l_ux * 13)), (l_y__3 + (l_uy * 13)), ((l_x__5 - (l_ux * 8)) - (l_uy * 11)), ((l_y__3 - (l_uy * 8)) + (l_ux * 11)), (l_x__5 - (l_ux * 3)), (l_y__3 - (l_uy * 3)), ((l_x__5 - (l_ux * 8)) + (l_uy * 11)), ((l_y__3 - (l_uy * 8)) - (l_ux * 11))], kg_U.al(((l_m__2.medic > 0) ? (-42422) : (-11699)), l_o__5)); } }
this.p.restore();
dynamic l_s__3 = hxAdd((this.landed + this.left), ((this.endless == true) ? '' : hxAdd(' / ', hxField(this.f, 'goal'))));
dynamic l_ww = (this.p.width(l_s__3, 17, true) + 22);
dynamic l_x__6 = ((this.a.rtl == true) ? ((l_w - l_ww) - 12) : 12);
this.a.box(l_x__6, (this.a.top + 14), l_ww, 32, 16, (-2146427864));
this.a.txt(l_s__3, (l_x__6 + (l_ww / 2)), (this.a.top + 30), 17, (-1), true, null, null); }
  void nw_kg_Tower(dynamic l_a) { nw_kg_Stage(l_a);
(this.T = <String, dynamic>{'x': 0, 'y': 0, 'w': 0, 'h': 0});
(this.V = <String, dynamic>{'x': 0, 'y': 0, 'w': 0, 'h': 0});
(this.near = HxStringMap()); }
}
class kg_Helps extends kg_Doc {
  static dynamic TOOLS = <dynamic>[<dynamic>['rope', '📿', 'Prayer rope', 'Count the Jesus Prayer quietly'], <dynamic>['rule', '🕯️', 'My rule of prayer', 'A small daily rule, ticked off each day'], <dynamic>['names', '📜', 'Names to remember', 'The living and the departed, for my prayers'], <dynamic>['thanks', '🙏', 'Thanksgiving journal', 'One line of thanks each day'], <dynamic>['fast', '🍲', 'Fasting helper', 'Today’s fast and simple meals']];
  static dynamic PRAYERS = <dynamic>[<dynamic>['Lord Jesus Christ, Son of God, have mercy on me, a sinner.', 'Jesus Prayer'], <dynamic>['Most Holy Theotokos, save us.', 'To the Theotokos'], <dynamic>['Lord, have mercy.', 'Lord, have mercy'], <dynamic>['Through the prayers of our holy fathers, Lord Jesus Christ our God, have mercy on us.', 'For the saints’ prayers']];
  static dynamic ITEMS = <dynamic>[<dynamic>['morning', '🌅', 'Morning prayers'], <dynamic>['psalm', '📖', 'A Psalm'], <dynamic>['gospel', '✝️', 'A chapter of the Gospel'], <dynamic>['epistle', '📜', 'A chapter of the Epistles'], <dynamic>['jesus', '📿', 'The Jesus Prayer'], <dynamic>['saint', '🕊️', 'The life of the saint of the day'], <dynamic>['evening', '🌙', 'Evening prayers'], <dynamic>['names', '📜', 'Pray for the names I remember']];
  static dynamic VERSES = <dynamic>[<dynamic>['Psalm 118:1', 'O give thanks unto the LORD; for he is good: because his mercy endureth for ever.'], <dynamic>['1 Thessalonians 5:18', 'In every thing give thanks: for this is the will of God in Christ Jesus concerning you.'], <dynamic>['Psalm 103:2', 'Bless the LORD, O my soul, and forget not all his benefits.'], <dynamic>['Colossians 3:15', 'And let the peace of God rule in your hearts, to the which also ye are called in one body; and be ye thankful.'], <dynamic>['Psalm 100:4', 'Enter into his gates with thanksgiving, and into his courts with praise: be thankful unto him, and bless his name.'], <dynamic>['James 1:17', 'Every good gift and every perfect gift is from above, and cometh down from the Father of lights.'], <dynamic>['Philippians 4:6', 'Be careful for nothing; but in every thing by prayer and supplication with thanksgiving let your requests be made known unto God.']];
  static dynamic KINDS = <dynamic>[<dynamic>['none', '', '🥳', 'No fasting', 'All foods are allowed. A day of joy.'], <dynamic>['fish', 'fish|ιχθύος|рыба|pescado|poisson|isda|मछली|鱼|السمك|fisch|peixe|vis|ryb|balık|риба|മത്സ്യ|pește|samaki|ماهی|مچھلی|মাছ|ikan|fisk', '🐟', 'Fish allowed', 'No meat, eggs or milk foods. Fish, oil and wine are allowed.'], <dynamic>['oil', 'oil|ελαίου|елей|aceite|huile|langis|तेल|油|الزيت|öl|azeite|olie|oliw|olej|yağ|уље|എണ്ണ|олія|untdelemn|mafuta|روغن|تیل|তেল|olja|minyak', '🫒', 'Oil and wine', 'No meat, fish, eggs or milk foods. Olive oil and wine are allowed.'], <dynamic>['dairy', 'meat fast|κρέας|без мяса|sin carne|sans viande|walang karne|मांस|戒肉|اللحم|ohne fleisch|fleischfasten|fleischlos|kein fleisch|sem carne|geen vlees|bez mięsa|etsiz|без меса|മാംസമില്ല|без м\'яса|fără carne|bila nyama|بدون گوشت|گوشت نہیں|মাংস ছাড়া|inget kött|tanpa daging', '🧀', 'No meat', 'No meat. Eggs, milk foods and fish are allowed.'], <dynamic>['strict', '', '🍞', 'Fast', 'No meat, fish, eggs or milk foods; no oil or wine on strict days.']];
  static dynamic MEALS = (() { { dynamic l_g = HxStringMap();
l_g.set('none', <dynamic>['Any good family meal, eaten with thanks']);
l_g.set('fish', <dynamic>['Baked fish with lemon and potatoes', 'Fish soup with vegetables', 'Rice with prawns and peppers']);
l_g.set('oil', <dynamic>['Lentil soup with olive oil', 'Beans in tomato sauce (fasolakia)', 'Pasta with vegetables and olive oil', 'Hummus with bread and salad', 'Stuffed peppers with rice']);
l_g.set('dairy', <dynamic>['An omelette with vegetables', 'Pasta with cheese', 'Rice pudding']);
l_g.set('strict', <dynamic>['Bread, fruit and nuts (no oil)', 'Boiled vegetables and rice, no oil', 'Lentils boiled with herbs, no oil', 'Fresh salad with lemon (no oil)']);
return l_g; } })();
  dynamic S;
  dynamic k = '';
  dynamic only = false;
  dynamic days = null;
  dynamic addN = <dynamic>['', ''];
  dynamic addD = '';
  dynamic setting = false;
  dynamic puls = 0.0;
  dynamic begin() { dynamic l_gthis = this;
dynamic l_s = this.p.get('helps');
(this.S = null);
try { { if (((l_s != null) && (l_s != ''))) { (this.S = HxJsonParser(l_s).doParse()); } } } catch (l_g) { {  } }
if ((this.S == null)) { (this.S = <String, dynamic>{}); }
if (((this.a.level != '') && (HxLambda.exists(kg_Helps.TOOLS, (dynamic l_t) { return (hxGet(l_t, 0) == l_gthis.a.level); }) == true))) { { (this.k = this.a.level);
(this.only = true); } }
this.top(); }
  dynamic save() { this.p.set('helps', HxJsonPrinter.print(this.S, null, null)); }
  dynamic g(dynamic l_o, dynamic l_f) { return HxReflect.field(l_o, l_f); }
  dynamic s(dynamic l_o, dynamic l_f, dynamic l_v) { HxReflect.setField(l_o, l_f, l_v); }
  dynamic part(dynamic l_f, dynamic l_d) { if ((this.g(this.S, l_f) == null)) { this.s(this.S, l_f, l_d); }
return this.g(this.S, l_f); }
  dynamic num(dynamic l_v, dynamic l_d) { if ((l_v == null)) { return l_d; }
dynamic l_i = HxStd.parseInt(HxStd.string(l_v));
if ((l_i == null)) { return l_d; } else { return l_i; } }
  dynamic today() { return kg_Doc.iso(HxDate.now()); }
  dynamic back() { if (((this.k == '') || (this.only == true))) { return false; }
this.go('');
return true; }
  dynamic go(dynamic l_id) { (this.k = l_id);
this.top();
this.a.touch(); }
  dynamic build() { dynamic l_gthis = this;
if ((this.k == '')) { { this.h1(this.a.T('Daily Helps', null));
this.note(this.a.T('Small helps for each day. What you write stays on this device only.', null));
this.gap(6);
{ dynamic l_g = 0;
dynamic l_g__1 = kg_Helps.TOOLS;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_id = hxGet(l_q, 0);
dynamic l_y0 = this.y;
this.inCard(() { l_gthis.say(hxAdd(hxAdd(hxGet(l_q, 1), '  '), l_gthis.a.T(hxGet(l_q, 2), null)), 18, l_gthis.brand, true, (-1), 4);
l_gthis.say(l_gthis.a.T(hxGet(l_q, 3), null), 14, l_gthis.dim, false, (-1), 4); }, null, null, null);
if (!(this.dry == true)) { this.a.spot(this.x, l_y0, this.w, ((this.y - l_y0) - 12), () { l_gthis.go(l_id); }); } } }
return null; } }
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_Helps.TOOLS;
while ((l_g__2 < l_g__3.length)) { dynamic l_q__1 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
if ((hxGet(l_q__1, 0) == this.k)) { this.h1(hxAdd(hxAdd(hxGet(l_q__1, 1), ' '), this.a.T(hxGet(l_q__1, 2), null))); } } }
{ final s_8 = this.k; if (s_8 == 'names') { this.names(); } else if (s_8 == 'rope') { this.rope(); } else if (s_8 == 'rule') { this.ruleP(); } else if (s_8 == 'thanks') { this.thanks(); } else { this.fast(); } } }
  dynamic prune(dynamic l_o, dynamic l_before) { dynamic l_g = 0;
dynamic l_g__1 = HxReflect.fields(l_o);
while ((l_g < l_g__1.length)) { dynamic l_f = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_f.compareTo(l_before) < 0)) { HxReflect.deleteField(l_o, l_f); } } }
  dynamic rope() { dynamic l_gthis = this;
dynamic l_R = this.part('rope', <String, dynamic>{'size': 100, 'prayer': 0, 'n': 0, 'days': <String, dynamic>{}});
dynamic l_d = this.today();
dynamic l_sz = this.num(hxField(l_R, 'size'), 100);
dynamic l_n = this.num(hxField(l_R, 'n'), 0);
dynamic l_pr = kg_U.clampI(this.num(hxField(l_R, 'prayer'), 0), 0, 3);
if ((hxField(l_R, 'days') == null)) { (hxPut(l_R, 'days', <String, dynamic>{})); }
dynamic l_td = this.num(this.g(hxField(l_R, 'days'), l_d), 0);
dynamic l_g = <dynamic>[];
{ HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxGet(hxGet(kg_Helps.PRAYERS, 0), 1), null), 'on': (0 == l_pr), 'f': () { (hxPut(l_R, 'prayer', 0));
l_gthis.save(); }});
HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxGet(hxGet(kg_Helps.PRAYERS, 1), 1), null), 'on': (1 == l_pr), 'f': () { (hxPut(l_R, 'prayer', 1));
l_gthis.save(); }});
HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxGet(hxGet(kg_Helps.PRAYERS, 2), 1), null), 'on': (2 == l_pr), 'f': () { (hxPut(l_R, 'prayer', 2));
l_gthis.save(); }});
HxArr.push(l_g, <String, dynamic>{'t': this.a.T(hxGet(hxGet(kg_Helps.PRAYERS, 3), 1), null), 'on': (3 == l_pr), 'f': () { (hxPut(l_R, 'prayer', 3));
l_gthis.save(); }}); }
this.chips(l_g, 14, null);
dynamic l_g__1 = <dynamic>[];
{ { dynamic l_c = 33;
HxArr.push(l_g__1, <String, dynamic>{'t': hxAdd(hxAdd(l_c, ' '), this.a.T('knots', null)), 'on': (l_c == l_sz), 'f': () { (hxPut(l_R, 'size', l_c));
if ((l_gthis.num(hxField(l_R, 'n'), 0) >= l_c)) { (hxPut(l_R, 'n', (l_c - 1))); }
l_gthis.save(); }}); }
{ dynamic l_c__1 = 50;
HxArr.push(l_g__1, <String, dynamic>{'t': hxAdd(hxAdd(l_c__1, ' '), this.a.T('knots', null)), 'on': (l_c__1 == l_sz), 'f': () { (hxPut(l_R, 'size', l_c__1));
if ((l_gthis.num(hxField(l_R, 'n'), 0) >= l_c__1)) { (hxPut(l_R, 'n', (l_c__1 - 1))); }
l_gthis.save(); }}); }
{ dynamic l_c__2 = 100;
HxArr.push(l_g__1, <String, dynamic>{'t': hxAdd(hxAdd(l_c__2, ' '), this.a.T('knots', null)), 'on': (l_c__2 == l_sz), 'f': () { (hxPut(l_R, 'size', l_c__2));
if ((l_gthis.num(hxField(l_R, 'n'), 0) >= l_c__2)) { (hxPut(l_R, 'n', (l_c__2 - 1))); }
l_gthis.save(); }}); }
{ dynamic l_c__3 = 150;
HxArr.push(l_g__1, <String, dynamic>{'t': hxAdd(hxAdd(l_c__3, ' '), this.a.T('knots', null)), 'on': (l_c__3 == l_sz), 'f': () { (hxPut(l_R, 'size', l_c__3));
if ((l_gthis.num(hxField(l_R, 'n'), 0) >= l_c__3)) { (hxPut(l_R, 'n', (l_c__3 - 1))); }
l_gthis.save(); }}); }
{ dynamic l_c__4 = 300;
HxArr.push(l_g__1, <String, dynamic>{'t': hxAdd(hxAdd(l_c__4, ' '), this.a.T('knots', null)), 'on': (l_c__4 == l_sz), 'f': () { (hxPut(l_R, 'size', l_c__4));
if ((l_gthis.num(hxField(l_R, 'n'), 0) >= l_c__4)) { (hxPut(l_R, 'n', (l_c__4 - 1))); }
l_gthis.save(); }}); } }
this.chips(l_g__1, 13, null);
this.gap(4);
this.say(this.a.T(hxGet(hxGet(kg_Helps.PRAYERS, l_pr), 0), null), 21, this.ink, true, 0, 12);
dynamic l_r = kg_U.min(kg_U.min((this.w * 0.4), 150), (this.HH * 0.24));
dynamic l_cx = (this.x + (this.w / 2));
dynamic l_cy = ((this.y + l_r) + 14);
if ((this.seen(((l_r * 2) + 30)) == true)) { { dynamic l_k2 = (1 + (this.puls * 0.05));
dynamic l_beads = hxInt(kg_U.min(l_sz, 100));
this.a.disc(l_cx, l_cy, (l_r * l_k2), this.soft);
this.p.begin();
this.p.arc(l_cx, l_cy, ((l_r * 0.78) * l_k2), ((l_r * 0.78) * l_k2), 0, 6.283185307179586);
this.p.grad(true, (l_cx - (l_r * 0.2)), (l_cy - (l_r * 0.25)), l_r, 0, <dynamic>[(-8765530), (-12708265)], <dynamic>[0, 1], false);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_beads;
while ((l_g__2 < l_g__3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_an = (-1.57079632679489656 + ((6.283185307179586 * l_i) / l_beads));
dynamic l_on = (l_i < ((l_n * l_beads) / l_sz));
this.a.disc((l_cx + ((HxMath.cos(l_an) * l_r) * 0.96)), (l_cy + ((HxMath.sin(l_an) * l_r) * 0.96)), kg_U.max(2.4, ((l_r * 2.6) / l_beads)), ((l_on == true) ? (-1922757) : kg_U.al(this.dim, 0.35))); } }
this.a.txt(hxAdd('', l_n), l_cx, (l_cy - 8), (l_r * 0.5), (-1), true, null, null);
this.a.txt(hxAdd('/ ', l_sz), l_cx, (l_cy + (l_r * 0.36)), (l_r * 0.17), (-855638017), null, null, null);
this.p.save();
this.p.move(l_cx, (l_cy - (l_r * 0.5)));
this.cross((l_r * 0.12));
this.p.restore();
this.a.spot((l_cx - l_r), (l_cy - l_r), (l_r * 2), (l_r * 2), () { dynamic l_m = (l_gthis.num(hxField(l_R, 'n'), 0) + 1);
l_gthis.s(hxField(l_R, 'days'), l_d, (l_gthis.num(l_gthis.g(hxField(l_R, 'days'), l_d), 0) + 1));
(l_gthis.puls = 1);
l_gthis.p.call('buzz', '15');
if ((l_m >= l_sz)) { { (l_m = 0);
l_gthis.p.call('buzz', '160');
l_gthis.a.sound('bell', null);
l_gthis.a.say(hxAdd('☦ ', l_gthis.a.T('The rope is finished. Glory to God!', null)), 3); } }
(hxPut(l_R, 'n', l_m));
l_gthis.prune(hxField(l_R, 'days'), kg_Doc.add(l_d, (-60)));
l_gthis.save(); }); } }
(this.y = (this.y + ((l_r * 2) + 34)));
this.say(hxAdd(hxAdd(hxAdd(hxAdd(this.a.T('Today', null), ': '), l_td), ' · '), this.a.T('Touch the circle for each prayer. Take your time.', null)), 14, this.dim, false, 0, 10);
this.chips(<dynamic>[<String, dynamic>{'t': hxAdd('↺ ', this.a.T('Start again', null)), 'on': false, 'f': () { (hxPut(l_R, 'n', 0));
l_gthis.save(); }}], 15, true);
this.note(this.a.T('Pray slowly and with attention, not for the number. How much to pray is best set with your spiritual father.', null)); }
  dynamic cross(dynamic l_u) { dynamic l_c = (-798086);
dynamic l_t = (l_u * 0.34);
this.a.seg(0, ((-l_u) * 1.5), 0, (l_u * 1.6), l_c, l_t);
this.a.seg(((-l_u) * 0.42), ((-l_u) * 1.05), (l_u * 0.42), ((-l_u) * 1.05), l_c, l_t);
this.a.seg(((-l_u) * 0.9), ((-l_u) * 0.5), (l_u * 0.9), ((-l_u) * 0.5), l_c, l_t);
this.a.seg(((-l_u) * 0.5), (l_u * 0.6), (l_u * 0.5), (l_u * 1.05), l_c, l_t); }
  dynamic live(dynamic l_dt) { if ((this.puls <= 0)) { return false; }
(this.puls = kg_U.max(0, (this.puls - (l_dt * 4))));
return true; }
  dynamic ruleP() { dynamic l_gthis = this;
dynamic l_U = this.part('rule', <String, dynamic>{'items': <String, dynamic>{'morning': 1, 'gospel': 1, 'jesus': 1, 'evening': 1}, 'jesus': 33, 'ticks': <String, dynamic>{}});
dynamic l_d = this.today();
if ((hxField(l_U, 'ticks') == null)) { (hxPut(l_U, 'ticks', <String, dynamic>{})); }
if ((hxField(l_U, 'items') == null)) { (hxPut(l_U, 'items', <String, dynamic>{})); }
dynamic l_tk = <dynamic>[this.g(hxField(l_U, 'ticks'), l_d)];
if ((hxGet(l_tk, 0) == null)) { { (hxSet(l_tk, 0, <String, dynamic>{}));
this.s(hxField(l_U, 'ticks'), l_d, hxGet(l_tk, 0));
this.prune(hxField(l_U, 'ticks'), kg_Doc.add(l_d, (-90))); } }
dynamic l_on; l_on = (dynamic l_o, dynamic l_f) { dynamic l_v = l_gthis.g(l_o, l_f);
if ((l_v != null)) { { if (!((HxStd.string(l_v) == '1') || (HxStd.string(l_v) == 'true'))) { return (HxStd.string(l_v) == 'True'); } else { return true; } } } else { return false; } };
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = kg_Helps.ITEMS;
while ((l_g__1 < l_g__2.length)) { dynamic l_i = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
if ((l_on(hxField(l_U, 'items'), hxGet(l_i, 0)) == true)) { HxArr.push(l_g, l_i); } } }
dynamic l_ch = l_g;
dynamic l_js = this.num(hxField(l_U, 'jesus'), 33);
this.say(this.date(l_d, null), 16, this.gold, true, null, null);
this.inCard(() { { dynamic l_g__3 = 0;
while ((l_g__3 < l_ch.length)) { dynamic l_i__1 = hxGet(l_ch, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_id = hxGet(l_i__1, 0);
l_gthis.check(hxAdd(hxAdd(hxAdd(hxGet(l_i__1, 1), ' '), l_gthis.a.T(hxGet(l_i__1, 2), null)), ((l_id == 'jesus') ? hxAdd(' × ', l_js) : '')), l_on(hxGet(l_tk, 0), l_id), () { l_gthis.s(hxGet(l_tk, 0), l_id, !(l_on(hxGet(l_tk, 0), l_id) == true));
l_gthis.a.sound('step', 0.6);
l_gthis.save(); }, 18); } }
if ((l_ch.length == 0)) { l_gthis.note(l_gthis.a.T('Choose below what your rule holds.', null)); } }, null, null, null);
dynamic l_c = 0;
dynamic l_e = <dynamic>[l_d];
while ((((l_ch.length > 0) && (this.g(hxField(l_U, 'ticks'), hxGet(l_e, 0)) != null)) && (HxLambda.foreach(l_ch, (dynamic l_i__2) { return l_on(l_gthis.g(hxField(l_U, 'ticks'), hxGet(l_e, 0)), hxGet(l_i__2, 0)); }) == true))) { (l_c = l_c + 1);
(hxSet(l_e, 0, kg_Doc.add(hxGet(l_e, 0), (-1)))); }
this.note(((l_c > 0) ? hxAdd(hxAdd(hxAdd('🔥 ', l_c), ' '), this.a.T('days in a row with the whole rule', null)) : this.a.T('Little by little: a small rule kept each day is better than a big one left.', null)));
this.h2(hxAdd('⚙️ ', this.a.T('What my rule holds', null)));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = kg_Helps.ITEMS;
while ((l_g__4 < l_g__5.length)) { dynamic l_i__3 = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_id__1 = hxGet(l_i__3, 0);
this.check(hxAdd(hxAdd(hxGet(l_i__3, 1), ' '), this.a.T(hxGet(l_i__3, 2), null)), l_on(hxField(l_U, 'items'), l_id__1), () { l_gthis.s(hxField(l_U, 'items'), l_id__1, ((l_on(hxField(l_U, 'items'), l_id__1) == true) ? 0 : 1));
l_gthis.save(); }, null); } }
this.gap(6);
this.note(this.a.T('Jesus Prayers each day', null));
dynamic l_g__6 = <dynamic>[];
{ { dynamic l_q = 12;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q), 'on': (l_q == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q));
l_gthis.save(); }}); }
{ dynamic l_q__1 = 33;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q__1), 'on': (l_q__1 == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q__1));
l_gthis.save(); }}); }
{ dynamic l_q__2 = 50;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q__2), 'on': (l_q__2 == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q__2));
l_gthis.save(); }}); }
{ dynamic l_q__3 = 100;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q__3), 'on': (l_q__3 == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q__3));
l_gthis.save(); }}); }
{ dynamic l_q__4 = 300;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q__4), 'on': (l_q__4 == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q__4));
l_gthis.save(); }}); }
{ dynamic l_q__5 = 500;
HxArr.push(l_g__6, <String, dynamic>{'t': hxAdd('', l_q__5), 'on': (l_q__5 == l_js), 'f': () { (hxPut(l_U, 'jesus', l_q__5));
l_gthis.save(); }}); } }
this.chips(l_g__6, null, null);
this.button(hxAdd('🖨 ', this.a.T('Print my rule', null)), () { dynamic l_gthis__1 = l_gthis.p;
dynamic l_value = hxAdd('🕯️ ', l_gthis.a.T('My rule of prayer', null));
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
while ((l_g__8 < l_ch.length)) { dynamic l_i__4 = hxGet(l_ch, l_g__8);
(l_g__8 = l_g__8 + 1);
HxArr.push(l_g__7, hxAdd(hxAdd(hxAdd(hxAdd('☐  ', hxGet(l_i__4, 1)), ' '), l_gthis.a.T(hxGet(l_i__4, 2), null)), ((hxGet(l_i__4, 0) == 'jesus') ? hxAdd(' × ', l_js) : ''))); } }
l_gthis__1.call('print', HxJsonPrinter.print(<String, dynamic>{'title': l_value, 'lines': l_g__7}, null, null)); }, null, null);
this.note(this.a.T('A rule of prayer is best made with your spiritual father or your priest.', null)); }
  dynamic names() { dynamic l_gthis = this;
dynamic l_N = this.part('names', <String, dynamic>{'living': <dynamic>[], 'departed': <dynamic>[]});
dynamic l_L = ((hxField(l_N, 'living') == null) ? <dynamic>[] : hxField(l_N, 'living'));
dynamic l_E = ((hxField(l_N, 'departed') == null) ? <dynamic>[] : hxField(l_N, 'departed'));
dynamic l_d = this.today();
(hxPut(l_N, 'living', l_L));
(hxPut(l_N, 'departed', l_E));
this.inCard(() { l_gthis.h3(hxAdd('🕯️ ', l_gthis.a.T('Reading the names', null)));
if ((l_L.length > 0)) { { l_gthis.words(l_gthis.a.T('Remember, O Lord, Thy servants, and have mercy on them:', null));
dynamic l_gthis__1 = l_gthis;
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_L.length)) { dynamic l_q = hxGet(l_L, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, hxField(l_q, 'n')); } }
l_gthis__1.say(HxArr.join(l_g, ', '), 19, l_gthis.ink, true, null, null); } }
if ((l_E.length > 0)) { { l_gthis.words(l_gthis.a.T('Give rest, O Lord, to the souls of Thy servants who have fallen asleep:', null));
dynamic l_gthis__2 = l_gthis;
dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
while ((l_g__3 < l_E.length)) { dynamic l_q__1 = hxGet(l_E, l_g__3);
(l_g__3 = l_g__3 + 1);
HxArr.push(l_g__2, hxField(l_q__1, 'n')); } }
l_gthis__2.say(HxArr.join(l_g__2, ', '), 19, l_gthis.ink, true, null, null);
l_gthis.words(l_gthis.a.T('Memory eternal.', null)); } }
if (((l_L.length + l_E.length) == 0)) { l_gthis.note(l_gthis.a.T('Write the names below. They stay on this device only.', null)); } }, null, null, null);
dynamic l_soon = <dynamic>[];
dynamic l_lim = kg_Doc.add(l_d, 30);
{ dynamic l_g__4 = 0;
while ((l_g__4 < l_E.length)) { dynamic l_q__2 = hxGet(l_E, l_g__4);
(l_g__4 = l_g__4 + 1);
dynamic l_f = hxField(l_q__2, 'd');
if (((l_f == null) || (l_f == ''))) { continue; }
{ { dynamic l_z_0 = 2;
dynamic l_z_1 = 0;
dynamic l_o = kg_Doc.add(l_f, l_z_0);
if (((l_o.compareTo(l_d) >= 0) && (l_o.compareTo(l_lim) <= 0))) { HxArr.push(l_soon, <dynamic>[l_o, hxField(l_q__2, 'n'), this.a.T(hxGet(<dynamic>['3rd day', '9th day', '40th day'], l_z_1), null)]); } }
{ dynamic l_z_0__1 = 8;
dynamic l_z_1__1 = 1;
dynamic l_o__1 = kg_Doc.add(l_f, l_z_0__1);
if (((l_o__1.compareTo(l_d) >= 0) && (l_o__1.compareTo(l_lim) <= 0))) { HxArr.push(l_soon, <dynamic>[l_o__1, hxField(l_q__2, 'n'), this.a.T(hxGet(<dynamic>['3rd day', '9th day', '40th day'], l_z_1__1), null)]); } }
{ dynamic l_z_0__2 = 39;
dynamic l_z_1__2 = 2;
dynamic l_o__2 = kg_Doc.add(l_f, l_z_0__2);
if (((l_o__2.compareTo(l_d) >= 0) && (l_o__2.compareTo(l_lim) <= 0))) { HxArr.push(l_soon, <dynamic>[l_o__2, hxField(l_q__2, 'n'), this.a.T(hxGet(<dynamic>['3rd day', '9th day', '40th day'], l_z_1__2), null)]); } } }
dynamic l_yy = HxDate.now().getFullYear();
{ dynamic l_g__5 = l_yy;
dynamic l_g__6 = (l_yy + 2);
while ((l_g__5 < l_g__6)) { dynamic l_u = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_o__3 = hxAdd(l_u, HxStr.substr(l_f, 4, null));
if ((((l_o__3.compareTo(l_f) > 0) && (l_o__3.compareTo(l_d) >= 0)) && (l_o__3.compareTo(l_lim) <= 0))) { HxArr.push(l_soon, <dynamic>[l_o__3, hxField(l_q__2, 'n'), this.a.T('Yearly memorial', null)]); } } } } }
if ((l_soon.length > 0)) { { HxArr.sort(l_soon, (dynamic l_q__3, dynamic l_z) { if ((hxGet(l_q__3, 0).compareTo(hxGet(l_z, 0)) < 0)) { return (-1); } else { return 1; } });
this.h2(hxAdd('📅 ', this.a.T('Days of remembrance soon', null)));
{ dynamic l_g__7 = 0;
while ((l_g__7 < l_soon.length)) { dynamic l_q__4 = hxGet(l_soon, l_g__7);
(l_g__7 = l_g__7 + 1);
this.words(hxAdd(hxAdd(hxAdd(hxAdd(this.date(hxGet(l_q__4, 0), 'short'), ' · '), hxGet(l_q__4, 1)), ' · '), hxGet(l_q__4, 2))); } } } }
{ dynamic l_g__8 = 0;
while ((l_g__8 < 2)) { dynamic l_i = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
dynamic l_l = ((l_i == 0) ? l_L : l_E);
this.h2(((l_i == 0) ? hxAdd('🌿 ', this.a.T('The living', null)) : hxAdd('🕊️ ', this.a.T('The departed', null))));
{ dynamic l_g__9 = 0;
while ((l_g__9 < l_l.length)) { dynamic l_q__5 = hxGet(l_l, l_g__9);
(l_g__9 = l_g__9 + 1);
dynamic l_o__4 = l_q__5;
dynamic l_f__1 = hxField(l_q__5, 'd');
this.row(hxAdd(HxStd.string(hxField(l_q__5, 'n')), (((l_f__1 != null) && (l_f__1 != '')) ? hxAdd(' · † ', this.date(l_f__1, 'dmy')) : '')), '✕', () { dynamic l_z__1 = l_gthis.a.T('Remove this?', null);
l_gthis.a.show('', ((l_z__1 == 'Remove this?') ? l_z__1 : l_z__1), hxField(l_o__4, 'n'), <dynamic>[<String, dynamic>{'t': l_gthis.a.T('Cancel', null), 'f': l_gthis.a.shut, 'main': true}, <String, dynamic>{'t': hxAdd('✕ ', hxField(l_o__4, 'n')), 'f': () { HxArr.remove(l_l, l_o__4);
l_gthis.save();
l_gthis.a.shut(); }, 'main': false}], l_gthis.a.shut, null); }, 17); } }
this.button(hxAdd('＋ ', this.a.T('A name (the baptismal name if you know it)', null)), () { l_gthis.a.type(l_gthis.a.T('A name (the baptismal name if you know it)', null), '', 60, (dynamic l_v) { if ((l_v == '')) { return null; }
if ((l_i == 0)) { { HxArr.push(l_l, <String, dynamic>{'n': l_v, 'd': ''});
l_gthis.save(); } } else { (kg_DayPick()..nw_kg_DayPick(l_gthis.a, l_gthis.a.T('Day of falling asleep (optional)', null), l_d, (dynamic l_z__2) { HxArr.push(l_l, <String, dynamic>{'n': l_v, 'd': l_z__2});
l_gthis.save(); })).show(); } }, null); }, null, null); } } }
  dynamic thanks() { dynamic l_gthis = this;
dynamic l_J = this.part('thanks', <String, dynamic>{});
dynamic l_d = this.today();
dynamic l_v = hxGet(kg_Helps.VERSES, hxMod(HxDate.now().getDate(), 7));
dynamic l_q = HxEReg('^(.*) (\\d+):(\\d+)\$', '');
l_q.match(hxGet(l_v, 0));
dynamic l_c = HxStd.parseInt(l_q.matched(2));
dynamic l_n = HxStd.parseInt(l_q.matched(3));
dynamic l_tx = <dynamic>[this.p.verse(l_q.matched(1), l_c, l_n, l_n)];
if (((hxGet(l_tx, 0) == null) || (hxGet(l_tx, 0) == ''))) { (hxSet(l_tx, 0, ((this.a.lg == 'en') ? hxGet(l_v, 1) : ''))); }
this.inCard(() { if ((hxGet(l_tx, 0) != '')) { l_gthis.say(hxAdd(hxAdd('“', hxGet(l_tx, 0)), '”'), 17, l_gthis.ink, false, (-1), 6); }
l_gthis.say(hxAdd(hxAdd(hxAdd(hxAdd(l_gthis.a.T(l_q.matched(1), null), ' '), l_c), ':'), l_n), 14, l_gthis.gold, true, null, null); }, 0, 14, (-1922757));
this.h3(this.date(l_d, null));
dynamic l_was = this.g(l_J, l_d);
this.field(((l_was == null) ? '' : l_was), this.a.T('Today I thank God for…', null), 500, true, (dynamic l_z) { if ((HxStringTools.trim(l_z) == '')) { HxReflect.deleteField(l_J, l_d); } else { l_gthis.s(l_J, l_d, l_z); }
l_gthis.save(); }, null);
dynamic l_ks = HxReflect.fields(l_J);
dynamic l_cn = 0;
{ dynamic l_g = 0;
while ((l_g < l_ks.length)) { dynamic l_f = hxGet(l_ks, l_g);
(l_g = l_g + 1);
if ((HxStr.substr(l_f, 0, 7) == HxStr.substr(l_d, 0, 7))) { (l_cn = l_cn + 1); } } }
this.note(hxAdd(hxAdd(hxAdd('🙏 ', l_cn), ' '), this.a.T('days of thanks this month', null)));
HxArr.sort(l_ks, (dynamic l_q__1, dynamic l_z__1) { if ((l_q__1.compareTo(l_z__1) < 0)) { return 1; } else { return (-1); } });
dynamic l_i = 0;
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_ks.length)) { dynamic l_f__1 = hxGet(l_ks, l_g__1);
(l_g__1 = l_g__1 + 1);
if (((l_f__1 != l_d) && (hxPost(l_i, l_i = l_i + 1) < 400))) { this.inCard(() { l_gthis.say(hxAdd(hxAdd(l_gthis.date(l_f__1, 'short'), ' '), HxStr.substr(l_f__1, 0, 4)), 14, l_gthis.gold, true, (-1), 4);
l_gthis.words(l_gthis.g(l_J, l_f__1)); }, null, null, null); } } } }
  dynamic fast() { dynamic l_gthis = this;
dynamic l_d = this.today();
if ((this.days == null)) { { (this.days = <String, dynamic>{});
try { { dynamic l_l = HxJsonParser(this.p.call('days', hxAdd(l_d, '|3'))).doParse();
{ dynamic l_g = 0;
while ((l_g < l_l.length)) { dynamic l_q = hxGet(l_l, l_g);
(l_g = l_g + 1);
this.s(this.days, hxField(l_q, 'date'), l_q); } } } } catch (l_g__1) { {  } } } }
{ dynamic l_g__2 = 0;
while ((l_g__2 < 3)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_z = kg_Doc.add(l_d, l_i);
dynamic l_q__1 = this.g(this.days, l_z);
dynamic l_f = ((l_q__1 == null) ? null : ((hxField(l_q__1, 'fast') == null) ? '' : hxField(l_q__1, 'fast')));
this.inCard(() { l_gthis.say(hxAdd(hxAdd(((l_i == 0) ? l_gthis.a.T('Today', null) : ((l_i == 1) ? l_gthis.a.T('Tomorrow', null) : l_gthis.date(l_z, 'weekday'))), ' · '), l_gthis.date(l_z, 'dm')), 17, l_gthis.ink, true, null, null);
if ((l_f == null)) { { l_gthis.note(l_gthis.a.T('The Church calendar could not be read (internet?).', null));
return null; } }
if (((hxField(l_q__1, 'feast') != null) && (hxField(l_q__1, 'feast') != ''))) { l_gthis.say(hxAdd('✦ ', hxField(l_q__1, 'feast')), 15, l_gthis.gold, true, null, null); }
dynamic l_kd = hxGet(kg_Helps.KINDS, 4);
if ((l_f == '')) { (l_kd = hxGet(kg_Helps.KINDS, 0)); } else { { dynamic l_g__3 = 1;
while ((l_g__3 < 4)) { dynamic l_m = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
dynamic l_hit = false;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = HxStr.split(hxGet(hxGet(kg_Helps.KINDS, l_m), 1), '|');
while ((l_g__4 < l_g__5.length)) { dynamic l_o = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((HxStr.indexOf(HxStr.toLowerCase(l_f), l_o, null) >= 0)) { (l_hit = true); } } }
if ((l_hit == true)) { { (l_kd = hxGet(kg_Helps.KINDS, l_m));
break; } } } } }
l_gthis.say(hxAdd(hxAdd(hxAdd(hxGet(l_kd, 2), ' '), l_gthis.a.T(hxGet(l_kd, 3), null)), ((l_f != '') ? hxAdd(' · ', l_f) : '')), 18, l_gthis.brand, true, null, null);
l_gthis.words(l_gthis.a.T(hxGet(l_kd, 4), null));
if ((l_i == 0)) { { l_gthis.note(l_gthis.a.T('Ideas for meals:', null));
{ dynamic l_g__6 = 0;
dynamic l_g__7 = kg_Helps.MEALS.get(hxGet(l_kd, 0));
while ((l_g__6 < l_g__7.length)) { dynamic l_m__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
l_gthis.say(hxAdd('•  ', l_gthis.a.T(l_m__1, null)), 16, l_gthis.ink, false, (-1), 4); } } } } }, null, null, null); } }
this.note(this.a.T('Fasting is for the soul: with prayer, almsgiving and kindness. Children, the sick, the elderly and mothers follow a lighter rule; your spiritual father sets your own.', null)); }
  void nw_kg_Helps(dynamic l_a) { nw_kg_Doc(l_a); }
}
class kg_Alphabet extends kg_Doc {
  static dynamic MAP = null;
  static dynamic TWO = (() { { dynamic l_g = HxStringMap();
l_g.set('sh', 20);
l_g.set('ch', 20);
l_g.set('th', 21);
l_g.set('ph', 16);
l_g.set('ts', 17);
l_g.set('tz', 17);
l_g.set('kh', 7);
l_g.set('qu', 18);
return l_g; } })();
  static dynamic SETS = <dynamic>[<dynamic>['a', 0], <dynamic>['b', 1], <dynamic>['cqk', 10], <dynamic>['d', 3], <dynamic>['eh', 4], <dynamic>['fp', 16], <dynamic>['g', 2], <dynamic>['ijy', 9], <dynamic>['l', 11], <dynamic>['m', 12], <dynamic>['n', 13], <dynamic>['o', 15], <dynamic>['r', 19], <dynamic>['s', 14], <dynamic>['t', 21], <dynamic>['uvw', 5], <dynamic>['z', 6], <dynamic>['α', 0], <dynamic>['β', 1], <dynamic>['γ', 2], <dynamic>['δ', 3], <dynamic>['ε', 4], <dynamic>['ζ', 6], <dynamic>['η', 7], <dynamic>['θ', 8], <dynamic>['ι', 9], <dynamic>['κχ', 10], <dynamic>['λ', 11], <dynamic>['μ', 12], <dynamic>['ν', 13], <dynamic>['οω', 15], <dynamic>['πφ', 16], <dynamic>['ρ', 19], <dynamic>['σς', 14], <dynamic>['τ', 21], <dynamic>['υ', 5], <dynamic>['а', 0], <dynamic>['б', 1], <dynamic>['вуў', 5], <dynamic>['г', 2], <dynamic>['д', 3], <dynamic>['еёэє', 4], <dynamic>['жз', 6], <dynamic>['ийыії', 9], <dynamic>['к', 10], <dynamic>['л', 11], <dynamic>['м', 12], <dynamic>['н', 13], <dynamic>['о', 15], <dynamic>['п', 16], <dynamic>['р', 19], <dynamic>['с', 14], <dynamic>['т', 21], <dynamic>['ф', 16], <dynamic>['х', 7], <dynamic>['цч', 17], <dynamic>['шщ', 20], <dynamic>['اأإآءٱ', 0], <dynamic>['ب', 1], <dynamic>['تث', 21], <dynamic>['ج', 2], <dynamic>['حخ', 7], <dynamic>['دذ', 3], <dynamic>['ر', 19], <dynamic>['ز', 6], <dynamic>['س', 14], <dynamic>['ش', 20], <dynamic>['صض', 17], <dynamic>['طظ', 8], <dynamic>['عغ', 15], <dynamic>['ف', 16], <dynamic>['ق', 18], <dynamic>['ك', 10], <dynamic>['ل', 11], <dynamic>['م', 12], <dynamic>['ن', 13], <dynamic>['هة', 4], <dynamic>['وؤ', 5], <dynamic>['يىئ', 9], <dynamic>['پ', 16], <dynamic>['ٹ', 21], <dynamic>['چگ', 2], <dynamic>['ڈ', 3], <dynamic>['ڑ', 19], <dynamic>['ژ', 6], <dynamic>['ک', 10], <dynamic>['ں', 13], <dynamic>['ہھۂۃۀ', 4], <dynamic>['یےۓ', 9], <dynamic>['א', 0], <dynamic>['ב', 1], <dynamic>['ג', 2], <dynamic>['ד', 3], <dynamic>['ה', 4], <dynamic>['ו', 5], <dynamic>['ז', 6], <dynamic>['ח', 7], <dynamic>['ט', 8], <dynamic>['י', 9], <dynamic>['כך', 10], <dynamic>['ל', 11], <dynamic>['מם', 12], <dynamic>['נן', 13], <dynamic>['ס', 14], <dynamic>['ע', 15], <dynamic>['פף', 16], <dynamic>['צץ', 17], <dynamic>['ק', 18], <dynamic>['ר', 19], <dynamic>['ש', 20], <dynamic>['ת', 21], <dynamic>['अआा', 0], <dynamic>['बभ', 1], <dynamic>['गघजझ', 2], <dynamic>['डढदध', 3], <dynamic>['हए ऐेै', 4], <dynamic>['वउऊुू', 5], <dynamic>['टठ', 8], <dynamic>['यइईिी', 9], <dynamic>['कख', 10], <dynamic>['ल', 11], <dynamic>['म', 12], <dynamic>['नणं', 13], <dynamic>['स', 14], <dynamic>['ओऔोौ', 15], <dynamic>['पफ', 16], <dynamic>['चछ', 17], <dynamic>['र', 19], <dynamic>['शष', 20], <dynamic>['तथ', 21], <dynamic>['അആാ', 0], <dynamic>['ബഭ', 1], <dynamic>['ഗഘജഝ', 2], <dynamic>['ഡഢദധ', 3], <dynamic>['ഹഎഏഐെേൈ', 4], <dynamic>['വഉഊുൂൗ', 5], <dynamic>['ടഠ', 8], <dynamic>['യഇഈിീ', 9], <dynamic>['കഖ', 10], <dynamic>['ലളൽൾഴ', 11], <dynamic>['മം', 12], <dynamic>['നണങഞൻൺ', 13], <dynamic>['സ', 14], <dynamic>['ഒഓഔൊോൌ', 15], <dynamic>['പഫ', 16], <dynamic>['ചഛ', 17], <dynamic>['രറർ', 19], <dynamic>['ശഷ', 20], <dynamic>['തഥ', 21], <dynamic>['অআা', 0], <dynamic>['বভ', 1], <dynamic>['গঘজঝ', 2], <dynamic>['ডঢদধ', 3], <dynamic>['হএঐেৈ', 4], <dynamic>['উঊুূ', 5], <dynamic>['টঠ', 8], <dynamic>['যইঈিী', 9], <dynamic>['কখ', 10], <dynamic>['ল', 11], <dynamic>['ম', 12], <dynamic>['নণঙঞং', 13], <dynamic>['স', 14], <dynamic>['ওঔোৌ', 15], <dynamic>['পফ', 16], <dynamic>['চছ', 17], <dynamic>['র', 19], <dynamic>['শষ', 20], <dynamic>['তথৎ', 21], <dynamic>['ہھ', 4], <dynamic>['پ', 16], <dynamic>['چ', 17], <dynamic>['ژ', 6], <dynamic>['ک', 10], <dynamic>['گ', 2], <dynamic>['یے', 9], <dynamic>['ٹ', 8], <dynamic>['ڈ', 3], <dynamic>['ڑ', 19], <dynamic>['ں', 13], <dynamic>['ґ', 2], <dynamic>['ј', 9], <dynamic>['љ', 11], <dynamic>['њ', 13], <dynamic>['ћђџ', 17]];
  static dynamic plain(dynamic l_s) { (l_s = HxStr.toLowerCase(l_s));
dynamic l_g = HxStringMap();
l_g.set('áàâãäåāăą', 'a');
l_g.set('çćč', 'c');
l_g.set('ďđ', 'd');
l_g.set('éèêëēėęě', 'e');
l_g.set('ğģ', 'g');
l_g.set('íìîïīįı', 'i');
l_g.set('ķ', 'k');
l_g.set('ļľł', 'l');
l_g.set('ñńņň', 'n');
l_g.set('óòôõöøōő', 'o');
l_g.set('ŕř', 'r');
l_g.set('śşšș', 's');
l_g.set('ťţț', 't');
l_g.set('úùûüūůű', 'u');
l_g.set('ýÿ', 'y');
l_g.set('źżž', 'z');
l_g.set('άἀ', 'α');
l_g.set('έ', 'ε');
l_g.set('ήἠ', 'η');
l_g.set('ίϊΐ', 'ι');
l_g.set('ό', 'ο');
l_g.set('ύϋΰ', 'υ');
l_g.set('ώ', 'ω');
dynamic l_f = l_g;
dynamic l_o = '';
{ dynamic l_g_offset = 0;
dynamic l_g_s = l_s;
while ((l_g_offset < l_g_s.length)) { dynamic l_c = HxStringTools.unsafeCodeAt(l_g_s, hxPost(l_g_offset, l_g_offset = l_g_offset + 1));
dynamic l_ch = kg_U.chr(l_c);
if (((l_c >= 768) && (l_c < 880))) { continue; }
{ dynamic l_k = l_f.keys();
while ((hxField(l_k, 'hasNext')() == true)) { dynamic l_k__1 = hxField(l_k, 'next')();
if ((HxStr.indexOf(l_k__1, l_ch, null) >= 0)) { { (l_ch = l_f.get(l_k__1));
break; } } } }
(l_o = hxAdd(l_o, l_ch)); } }
return l_o; }
  static dynamic spell(dynamic l_s) { dynamic l_g = <dynamic>[];
{ dynamic l_g_offset = 0;
dynamic l_g_s = kg_Alphabet.plain(l_s);
while ((l_g_offset < l_g_s.length)) { dynamic l_c = HxStringTools.unsafeCodeAt(l_g_s, hxPost(l_g_offset, l_g_offset = l_g_offset + 1));
HxArr.push(l_g, kg_U.chr(l_c)); } }
dynamic l_l = l_g;
dynamic l_o = <dynamic>[];
dynamic l_i = 0;
while ((l_i < l_l.length)) { dynamic l_t = hxAdd(hxGet(l_l, l_i), (((l_i + 1) < l_l.length) ? hxGet(l_l, (l_i + 1)) : ''));
dynamic l_c__1 = hxGet(l_l, l_i);
(l_i = l_i + 1);
if ((kg_Alphabet.TWO.exists(l_t) == true)) { { HxArr.push(l_o, kg_Alphabet.TWO.get(l_t));
(l_i = l_i + 1); } } else { if (((l_c__1 == 'x') || (l_c__1 == 'ξ'))) { { HxArr.push(l_o, 10);
HxArr.push(l_o, 14); } } else { if ((l_c__1 == 'ψ')) { { HxArr.push(l_o, 16);
HxArr.push(l_o, 14); } } else { if ((l_c__1 == 'ю')) { { HxArr.push(l_o, 9);
HxArr.push(l_o, 5); } } else { if ((l_c__1 == 'я')) { { HxArr.push(l_o, 9);
HxArr.push(l_o, 0); } } else { if ((l_c__1 == ' ')) { { if (((l_o.length > 0) && (hxGet(l_o, (l_o.length - 1)) >= 0))) { HxArr.push(l_o, (-1)); } } } else { if ((kg_Alphabet.MAP.exists(l_c__1) == true)) { HxArr.push(l_o, kg_Alphabet.MAP.get(l_c__1)); } } } } } } } }
while (((l_o.length > 0) && (hxGet(l_o, (l_o.length - 1)) < 0))) { HxArr.pop(l_o); }
return l_o; }
  dynamic D;
  dynamic name = '';
  dynamic begin() { (this.D = this.a.json('pages/alphabet'));
this.top();
if ((kg_Alphabet.MAP == null)) { { (kg_Alphabet.MAP = HxStringMap());
{ dynamic l_g = 0;
dynamic l_g__1 = kg_Alphabet.SETS;
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_g__2 = 0;
dynamic l_g__3 = kg_U.letters(HxStringTools.replace(hxGet(l_q, 0), ' ', ''));
while ((l_g__2 < l_g__3.length)) { dynamic l_c = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
{ dynamic l_g_offset = 0;
dynamic l_g_s = l_c;
while ((l_g_offset < l_g_s.length)) { dynamic l_z = HxStringTools.unsafeCodeAt(l_g_s, hxPost(l_g_offset, l_g_offset = l_g_offset + 1));
{ dynamic l_this_ = kg_Alphabet.MAP;
dynamic l_k = kg_U.chr(l_z);
dynamic l_v = hxGet(l_q, 1);
l_this_.set(l_k, l_v); } } } } } } } } } }
  dynamic glyph(dynamic l_i, dynamic l_xx, dynamic l_yy, dynamic l_s) { this.p.img(((this.dark == true) ? 'alpha-l.png' : 'alpha-d.png'), (l_i * 64), 0, 64, 64, l_xx, l_yy, l_s, l_s); }
  dynamic build() { dynamic l_gthis = this;
if ((this.D == null)) { return null; }
this.h1(hxField(this.D, 'title'));
this.words(hxField(this.D, 'intro'));
this.h2(hxField(this.D, 'chart'));
dynamic l_L = hxField(this.D, 'letters');
dynamic l_n = hxInt(kg_U.clamp(HxMath.floor((this.w / 92)), 3, 8));
dynamic l_i = 0;
while ((l_i < 22)) { dynamic l_i0 = l_i;
this.cols(l_n, (dynamic l_c) { dynamic l_j = (l_i0 + ((l_gthis.a.rtl == true) ? l_c : ((l_n - 1) - l_c)));
if ((l_j >= 22)) { { (l_gthis.y = (l_gthis.y + 1));
return null; } }
dynamic l_h = (92 + (16 * l_gthis.fs));
if ((l_gthis.seen(l_h) == true)) { { l_gthis.a.box(l_gthis.x, l_gthis.y, l_gthis.w, l_h, 12, l_gthis.cardC);
l_gthis.a.edge(l_gthis.x, l_gthis.y, l_gthis.w, l_h, 12, l_gthis.line, 1);
l_gthis.glyph(l_j, ((l_gthis.x + (l_gthis.w / 2)) - 24), (l_gthis.y + 5), 48);
l_gthis.a.txt(hxAdd(hxAdd(hxGet(hxGet(l_L, l_j), 0), '  '), hxGet(hxGet(l_L, l_j), 1)), (l_gthis.x + (l_gthis.w / 2)), (l_gthis.y + 64), 14, l_gthis.ink, true, 0, (l_gthis.w - 8));
l_gthis.a.txt(hxGet(hxGet(l_L, l_j), 2), (l_gthis.x + (l_gthis.w / 2)), (l_gthis.y + 84), (12 * kg_U.min(l_gthis.fs, 1.2)), l_gthis.dim, false, 0, (l_gthis.w - 8)); } }
(l_gthis.y = (l_gthis.y + l_h)); }, 8);
(l_i = (l_i + l_n));
(this.y = (this.y + 8)); }
this.note(hxField(this.D, 'note'));
this.gap(4);
this.pic('alphabet.jpg', 0, 0, 560, 733, 300, null);
this.say(hxField(this.D, 'photo'), 13, this.dim, false, 0, null);
this.words(hxField(this.D, 'older'));
dynamic l_ps = 0;
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.D, 'cols');
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxGet(l_q, 0) == 'h3')) { this.h2(hxGet(l_q, 1)); } else { { this.words(hxGet(l_q, 1));
if ((hxPost(l_ps, l_ps = l_ps + 1) == 0)) { this.family(); } } } } }
this.inCard(() { l_gthis.h3(hxField(l_gthis.D, 'wlabel'));
l_gthis.field(l_gthis.name, hxField(l_gthis.D, 'ph'), 30, false, (dynamic l_s) { (l_gthis.name = l_s); }, hxField(l_gthis.D, 'wlabel'));
dynamic l_ls = kg_Alphabet.spell(l_gthis.name);
if ((l_ls.length > 0)) { { dynamic l_s__1 = kg_U.min(54, (l_gthis.w / 7));
dynamic l_per = hxInt((l_gthis.w / l_s__1));
dynamic l_r = 0;
while (((l_r * l_per) < l_ls.length)) { dynamic l_m = hxInt(kg_U.min(l_per, (l_ls.length - (l_r * l_per))));
if ((l_gthis.seen(l_s__1) == true)) { { dynamic l_g__2 = 0;
dynamic l_g__3 = l_m;
while ((l_g__2 < l_g__3)) { dynamic l_k = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_g__4 = hxGet(l_ls, ((l_r * l_per) + l_k));
if ((l_g__4 >= 0)) { l_gthis.glyph(l_g__4, (((l_gthis.x + (l_gthis.w / 2)) + ((l_m * l_s__1) / 2)) - ((l_k + 1) * l_s__1)), l_gthis.y, l_s__1); } } } }
(l_gthis.y = (l_gthis.y + (l_s__1 + 4)));
(l_r = l_r + 1); }
dynamic l_gthis__1 = l_gthis;
dynamic l_g__5 = <dynamic>[];
{ dynamic l_g__6 = 0;
while ((l_g__6 < l_ls.length)) { dynamic l_g__7 = hxGet(l_ls, l_g__6);
(l_g__6 = l_g__6 + 1);
HxArr.push(l_g__5, ((l_g__7 < 0) ? '·' : hxGet(hxGet(l_L, l_g__7), 0))); } }
l_gthis__1.say(HxArr.join(l_g__5, ' '), 15, l_gthis.gold, true, 0, null); } }
l_gthis.note(hxField(l_gthis.D, 'wnote')); }, 0, 16, (-1922757));
dynamic l_tw = hxField(this.D, 'taw');
dynamic l_first = true;
{ dynamic l_g__8 = 0;
dynamic l_g__9 = l_tw;
while ((l_g__8 < l_g__9.length)) { dynamic l_q__1 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
if ((hxGet(l_q__1, 0) == 'h3')) { { this.h2(hxGet(l_q__1, 1));
if ((l_first == true)) { { (l_first = false);
this.inCard(() { l_gthis.pic('taw.png', 0, 0, 160, 160, 110, 0); }, ((this.dark == true) ? (-528419) : 0), null, null); } } } } else { if ((hxGet(l_q__1, 0) == 'q')) { this.say(hxGet(l_q__1, 1), 17, this.ink, false, (-1), 4); } else { if ((hxGet(l_q__1, 0) == 'cite')) { this.say(hxGet(l_q__1, 1), 14, this.gold, true, null, null); } else { this.words(hxGet(l_q__1, 1)); } } } } }
this.note(hxField(this.D, 'src')); }
  dynamic family() { dynamic l_hd = hxField(this.D, 'head');
dynamic l_rows = hxField(this.D, 'rows');
dynamic l_n = l_hd.length;
dynamic l_cw = (this.w / l_n);
dynamic l_rh = 44.0;
if ((this.seen(34) == true)) { { this.a.box(this.x, this.y, this.w, 34, 8, this.soft);
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_c = hxPost(l_g, l_g = l_g + 1);
this.a.txt(hxGet(l_hd, l_c), (this.x + (l_cw * (((this.a.rtl == true) ? ((l_n - 1) - l_c) : l_c) + 0.5))), (this.y + 17), 12.5, this.brand, true, 0, (l_cw - 4)); } } } }
(this.y = (this.y + 36));
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_rows.length;
while ((l_g__2 < l_g__3)) { dynamic l_r = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((this.seen(l_rh) == true)) { { dynamic l_ix = 0;
{ dynamic l_g__4 = 0;
dynamic l_g__5 = hxField(this.D, 'letters');
while ((l_g__4 < l_g__5.length)) { dynamic l_k = hxGet(l_g__5, l_g__4);
(l_g__4 = l_g__4 + 1);
if ((hxGet(l_k, 0) == hxGet(hxGet(l_rows, l_r), 0))) { break; }
(l_ix = l_ix + 1); } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = l_n;
while ((l_g__6 < l_g__7)) { dynamic l_c__1 = hxPost(l_g__6, l_g__6 = l_g__6 + 1);
dynamic l_xx = (this.x + (l_cw * (((this.a.rtl == true) ? ((l_n - 1) - l_c__1) : l_c__1) + 0.5)));
if ((l_c__1 == 0)) { { if ((l_ix < 22)) { this.glyph(l_ix, (l_xx - 17), (this.y + 1), 32); }
this.a.txt(hxGet(hxGet(l_rows, l_r), 0), l_xx, (this.y + 37), 9.5, this.dim, false, 0, (l_cw - 2)); } } else { this.a.txt(hxGet(hxGet(l_rows, l_r), l_c__1), l_xx, (this.y + (l_rh / 2)), 20, this.ink, true, null, null); } } }
this.a.seg(this.x, (this.y + l_rh), (this.x + this.w), (this.y + l_rh), this.line, 1); } }
(this.y = (this.y + l_rh)); } }
(this.y = (this.y + 12)); }
  void nw_kg_Alphabet(dynamic l_a) { nw_kg_Doc(l_a); }
}
class kg_Measures extends kg_Doc {
  static dynamic f2(dynamic l_s, dynamic l_a, [dynamic l_b]) { l_b ??= ''; return HxStringTools.replace(HxStringTools.replace(l_s, '%1', l_a), '%2', l_b); }
  dynamic B;
  dynamic D;
  dynamic tab = 'length';
  dynamic unit = 'cubit';
  dynamic amount = '1';
  dynamic by = HxStringMap();
  dynamic hl = '';
  dynamic ask = HxStringMap();
  dynamic qi = 0;
  dynamic qs = 0;
  dynamic qp = (-1);
  dynamic begin() { (this.B = this.a.json('pages/measures'));
(this.D = this.a.json('pages/measures'));
(this.D = HxJsonParser(((this.p.data(hxAdd(hxAdd('pages/measures-', this.a.lg), '.json')) == '') ? this.p.data('pages/measures-en.json') : this.p.data(hxAdd(hxAdd('pages/measures-', this.a.lg), '.json')))).doParse());
(this.B = HxJsonParser(this.p.data('pages/measures.json')).doParse());
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.B, 'units');
while ((l_g < l_g__1.length)) { dynamic l_u = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
{ dynamic l_v = l_u;
this.by.set(hxField(l_u, 'id'), l_v); } } }
this.top();
if ((this.by.exists(this.a.level) == true)) { { (this.unit = this.a.level);
(this.tab = hxField(this.by.get(this.unit), 'tab'));
(this.hl = this.unit);
this.jump(hxAdd('ms-', this.unit)); } } }
  dynamic T(dynamic l_k) { return HxReflect.field(hxField(this.D, 't'), l_k); }
  dynamic un(dynamic l_id) { dynamic l_u = HxReflect.field(hxField(this.D, 'u'), l_id);
if ((l_u == null)) { return <dynamic>[l_id, '', '']; } else { return l_u; } }
  dynamic short(dynamic l_id) { return HxEReg('\\s*\\(.*\\)\\s*\$', '').replace(hxGet(this.un(l_id), 0), ''); }
  dynamic comma() { return (HxArr.indexOf(<dynamic>['de', 'es', 'fr', 'el', 'ru', 'pt', 'nl', 'pl', 'id', 'sv', 'ro', 'uk', 'sr', 'tr'], this.a.lg, null) >= 0); }
  dynamic numS(dynamic l_v, dynamic l_sig) { if ((l_v == 0)) { return '0'; }
dynamic l_dec = 0;
if ((l_sig == true)) { { dynamic l_e = HxMath.floor(((HxMath.log(HxMath.abs(l_v)) / HxMath.log(10)) + 1e-9));
dynamic l_m = HxMath.pow(10, (2 - l_e));
(l_v = (HxMath.round((l_v * l_m)) / l_m));
(l_dec = hxInt(kg_U.max(0, (2 - l_e)))); } } else { (l_v = HxMath.round(l_v)); }
dynamic l_s = hxAdd('', HxMath.fround(0));
dynamic l_ip = HxMath.ffloor((l_v + 1e-9));
dynamic l_fr = (l_v - l_ip);
dynamic l_t = '';
if (((l_dec > 0) && (l_fr > 1e-9))) { { dynamic l_k = hxInt(HxMath.round((l_fr * HxMath.pow(10, l_dec))));
(l_t = HxStringTools.lpad(hxAdd('', l_k), '0', l_dec));
while (((l_t.length > 0) && (HxStr.charAt(l_t, (l_t.length - 1)) == '0'))) { (l_t = HxStr.substr(l_t, 0, (l_t.length - 1))); } } }
dynamic l_z = hxAdd('', hxInt(l_ip));
dynamic l_g = HxStringMap();
l_g.set('de', '.');
l_g.set('es', '.');
l_g.set('pt', '.');
l_g.set('nl', '.');
l_g.set('id', '.');
l_g.set('el', '.');
l_g.set('ro', '.');
l_g.set('sr', '.');
l_g.set('tr', '.');
l_g.set('fr', ' ');
l_g.set('ru', ' ');
l_g.set('pl', ' ');
l_g.set('sv', ' ');
l_g.set('uk', ' ');
dynamic l_g__1 = l_g;
dynamic l_sp = ((l_g__1.exists(this.a.lg) == true) ? l_g__1.get(this.a.lg) : ',');
if (!((l_z.length == 4) && (HxArr.indexOf(<dynamic>['es', 'pl', 'pt'], this.a.lg, null) >= 0))) { { dynamic l_o = '';
dynamic l_i = l_z.length;
dynamic l_st = 3;
while ((l_i > l_st)) { (l_o = hxAdd(hxAdd(l_sp, HxStr.substr(l_z, (l_i - l_st), l_st)), l_o));
(l_i = (l_i - l_st));
if ((HxArr.indexOf(<dynamic>['hi', 'bn'], this.a.lg, null) >= 0)) { (l_st = 2); } }
(l_z = hxAdd(HxStr.substr(l_z, 0, l_i), l_o)); } }
(l_s = hxAdd(l_z, ((l_t == '') ? '' : hxAdd(((this.comma() == true) ? ',' : '.'), l_t))));
if ((this.a.lg == 'bn')) { { dynamic l_r = '';
{ dynamic l_g__2 = 0;
dynamic l_g__3 = l_s.length;
while ((l_g__2 < l_g__3)) { dynamic l_c = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
dynamic l_q = HxStr.charCodeAt(l_s, l_c);
(l_r = hxAdd(l_r, (((l_q >= 48) && (l_q < 58)) ? kg_U.chr(((2534 + l_q) - 48)) : HxStr.charAt(l_s, l_c)))); } }
return l_r; } }
return l_s; }
  dynamic n3(dynamic l_v) { return this.numS(l_v, true); }
  dynamic n0(dynamic l_v) { return this.numS(l_v, false); }
  dynamic sy3(dynamic l_k) { dynamic l_ru = (HxArr.indexOf(<dynamic>['ru', 'uk', 'sr'], this.a.lg, null) >= 0);
dynamic l_this_;
if ((l_ru == true)) { { dynamic l_g = HxStringMap();
l_g.set('mm', 'мм');
l_g.set('cm', 'см');
l_g.set('m', 'м');
l_g.set('km', 'км');
l_g.set('g', 'г');
l_g.set('kg', 'кг');
l_g.set('t', 'т');
l_g.set('ml', 'мл');
l_g.set('l', 'л');
l_g.set('m2', 'м²');
l_g.set('ha', ((this.a.lg == 'sr') ? 'ха' : 'га'));
(l_this_ = l_g); } } else { { dynamic l_g__1 = HxStringMap();
l_g__1.set('mm', 'mm');
l_g__1.set('cm', 'cm');
l_g__1.set('m', 'm');
l_g__1.set('km', 'km');
l_g__1.set('g', 'g');
l_g__1.set('kg', 'kg');
l_g__1.set('t', 't');
l_g__1.set('ml', 'ml');
l_g__1.set('l', 'L');
l_g__1.set('m2', 'm²');
l_g__1.set('ha', 'ha');
(l_this_ = l_g__1); } }
return l_this_.get(l_k); }
  dynamic iso2(dynamic l_s) { if (((l_s == '') || !(this.a.rtl == true))) { return l_s; } else { return hxAdd(hxAdd('⁦', l_s), '⁩'); } }
  dynamic metric(dynamic l_k, dynamic l_v) { return this.iso2((() { if ((l_k == 'len')) { { 
return ((l_v < 0.01) ? hxAdd(hxAdd(this.n3((l_v * 1000)), ' '), this.sy3('mm')) : ((l_v < 1) ? hxAdd(hxAdd(this.n3((l_v * 100)), ' '), this.sy3('cm')) : ((l_v < 1000) ? hxAdd(hxAdd(this.n3(l_v), ' '), this.sy3('m')) : hxAdd(hxAdd(this.n3((l_v / 1000)), ' '), this.sy3('km'))))); } } else { if ((l_k == 'area')) { { 
return ((l_v < 10000) ? hxAdd(hxAdd(this.n0(l_v), ' '), this.sy3('m2')) : hxAdd(hxAdd(this.n3((l_v / 10000)), ' '), this.sy3('ha'))); } } else { if ((l_k == 'cap')) { { 
return ((l_v < 1) ? hxAdd(hxAdd(this.n3((l_v * 1000)), ' '), this.sy3('ml')) : hxAdd(hxAdd(this.n3(l_v), ' '), this.sy3('l'))); } } else { if (((l_k == 'wt') || (l_k == 'gold'))) { { 
return ((l_v < 1000) ? hxAdd(hxAdd(this.n3(l_v), ' '), this.sy3('g')) : ((l_v < 1e6) ? hxAdd(hxAdd(this.n3((l_v / 1000)), ' '), this.sy3('kg')) : hxAdd(hxAdd(this.n3((l_v / 1e6)), ' '), this.sy3('t')))); } } else { return ''; } } } } })()); }
  dynamic imperial(dynamic l_k, dynamic l_v) { dynamic l_s = '';
if ((l_k == 'len')) { { dynamic l_i = (l_v / 0.0254);
(l_s = ((l_i < 12) ? hxAdd(this.n3(l_i), ' in') : ((l_v < 1609) ? hxAdd(this.n3((l_v / 0.3048)), ' ft') : hxAdd(this.n3((l_v / 1609.344)), ' mi')))); } } else { if ((l_k == 'area')) { (l_s = hxAdd(this.n3((l_v / 4046.86)), ' acres')); } else { if ((l_k == 'cap')) { (l_s = ((l_v < 0.946) ? hxAdd(this.n3((l_v / 0.0295735)), ' US fl oz') : ((l_v < 3.785) ? hxAdd(this.n3((l_v / 0.946353)), ' US qt') : hxAdd(hxAdd(hxAdd(this.n3((l_v / 3.78541)), ' US gal · '), this.n3((l_v / 4.54609))), ' imp gal')))); } else { if (((l_k == 'wt') || (l_k == 'gold'))) { { dynamic l_o = (l_v / 28.3495);
(l_s = ((l_o < 16) ? hxAdd(this.n3(l_o), ' oz') : hxAdd(this.n3((l_v / 453.592)), ' lb'))); } } } } }
return this.iso2(l_s); }
  dynamic money(dynamic l_v) { if ((l_v < 0.999)) { return kg_Measures.f2(this.T('convPart'), this.n0((1 / l_v)), null); }
if ((l_v < 1.001)) { return this.T('convDay'); }
dynamic l_s = kg_Measures.f2(this.T('convDays'), this.n0(l_v), null);
if ((l_v >= 300)) { (l_s = hxAdd(l_s, hxAdd(' · ', kg_Measures.f2(this.T('convYears'), this.n3((l_v / 300)), null)))); }
return l_s; }
  dynamic value(dynamic l_u, [dynamic l_k]) { l_k ??= 1; dynamic l_v = (hxField(l_u, 'v') * l_k);
if ((hxField(l_u, 'kind') == 'money')) { return <String, dynamic>{'main': this.money(l_v), 'sub': '', 'range': ''}; }
dynamic l_m = this.metric(hxField(l_u, 'kind'), l_v);
return <String, dynamic>{'main': hxAdd('≈ ', ((hxField(l_u, 'kind') == 'gold') ? kg_Measures.f2(this.T('convGold'), l_m, null) : l_m)), 'sub': this.imperial(hxField(l_u, 'kind'), l_v), 'range': ((hxField(l_u, 'hi') > (hxField(l_u, 'lo') * 1.02)) ? kg_Measures.f2(this.T('convRange'), this.metric(hxField(l_u, 'kind'), (hxField(l_u, 'lo') * l_k)), this.metric(hxField(l_u, 'kind'), (hxField(l_u, 'hi') * l_k))) : '')}; }
  dynamic refT(dynamic l_r) { dynamic l_m = HxReflect.field(hxField(this.D, 'refmap'), l_r);
if ((l_m != null)) { (l_r = l_m); }
dynamic l_q = HxStr.split(l_r, ' ');
dynamic l_b = HxReflect.field(hxField(this.D, 'books'), hxGet(l_q, 0));
if ((l_b == null)) { (l_b = hxGet(l_q, 0)); }
if ((this.a.lg == 'de')) { (l_b = HxEReg('^([1-4]) ', '').replace(l_b, '\$1. ')); }
return hxAdd(hxAdd(l_b, ' '), ((this.a.lg == 'de') ? HxStringTools.replace(hxGet(l_q, 1), ':', ',') : hxGet(l_q, 1))); }
  dynamic refs(dynamic l_l) { dynamic l_gthis = this;
this.say(hxAdd(HxStd.string(this.T('verses')), ':'), 13.5, this.dim, true, (-1), 3);
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < l_l.length)) { dynamic l_r = hxGet(l_l, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': this.refT(l_r), 'on': false, 'f': () { l_gthis.p.call('ref', l_r); }}); } }
this.chips(l_g, 13, null); }
  dynamic build() { dynamic l_gthis = this;
this.h1(this.T('title'));
this.words(this.T('intro'));
dynamic l_u = this.by.get(this.unit);
dynamic l_am = HxStd.parseFloat(HxStringTools.replace(this.amount, ',', '.'));
if (((HxMath.isNaN(l_am) == true) || (l_am < 0))) { (l_am = 1); }
dynamic l_v = this.value(l_u, l_am);
this.inCard(() { l_gthis.h2(hxAdd('⚖️ ', HxStd.string(l_gthis.T('convTitle'))));
l_gthis.note(l_gthis.T('convAmount'));
l_gthis.field(l_gthis.amount, l_gthis.T('convAmount'), 12, false, (dynamic l_s) { (l_gthis.amount = ((l_s == '') ? '1' : l_s)); }, l_gthis.T('convAmount'));
dynamic l_gthis__1 = l_gthis;
dynamic l_g = <dynamic>[];
{ { dynamic l_q = '1';
HxArr.push(l_g, <String, dynamic>{'t': l_q, 'on': (l_q == l_gthis.amount), 'f': () { (l_gthis.amount = l_q); }}); }
{ dynamic l_q__1 = '2';
HxArr.push(l_g, <String, dynamic>{'t': l_q__1, 'on': (l_q__1 == l_gthis.amount), 'f': () { (l_gthis.amount = l_q__1); }}); }
{ dynamic l_q__2 = '3';
HxArr.push(l_g, <String, dynamic>{'t': l_q__2, 'on': (l_q__2 == l_gthis.amount), 'f': () { (l_gthis.amount = l_q__2); }}); }
{ dynamic l_q__3 = '5';
HxArr.push(l_g, <String, dynamic>{'t': l_q__3, 'on': (l_q__3 == l_gthis.amount), 'f': () { (l_gthis.amount = l_q__3); }}); }
{ dynamic l_q__4 = '10';
HxArr.push(l_g, <String, dynamic>{'t': l_q__4, 'on': (l_q__4 == l_gthis.amount), 'f': () { (l_gthis.amount = l_q__4); }}); }
{ dynamic l_q__5 = '100';
HxArr.push(l_g, <String, dynamic>{'t': l_q__5, 'on': (l_q__5 == l_gthis.amount), 'f': () { (l_gthis.amount = l_q__5); }}); } }
l_gthis__1.chips(l_g, 14, null);
l_gthis.note(l_gthis.T('convUnit'));
l_gthis.button(hxAdd('▾  ', HxStd.string(hxGet(l_gthis.un(l_gthis.unit), 0))), l_gthis.pickUnit, false, true);
l_gthis.say(hxField(l_v, 'main'), 24, l_gthis.brand, true, (-1), 4);
if ((hxField(l_v, 'sub') != '')) { l_gthis.say(hxField(l_v, 'sub'), 15, l_gthis.ink, false, (-1), 4); }
l_gthis.note(hxField(l_v, 'range'));
l_gthis.button(hxAdd(HxStd.string(hxGet(l_gthis.un(l_gthis.unit), 0)), ((l_gthis.a.rtl == true) ? ' ←' : ' →')), () { (l_gthis.tab = hxField(l_u, 'tab'));
(l_gthis.hl = l_gthis.unit);
l_gthis.jump(hxAdd('ms-', l_gthis.unit)); }, null, null); }, 0, 16, (-1922757));
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
dynamic l_g__3 = hxField(this.B, 'tabs');
while ((l_g__2 < l_g__3.length)) { dynamic l_q__6 = hxGet(l_g__3, l_g__2);
(l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, <String, dynamic>{'t': this.T(hxAdd('tab.', HxStd.string(l_q__6))), 'on': (l_q__6 == this.tab), 'f': () { (l_gthis.tab = l_q__6);
(l_gthis.hl = ''); }}); } }
this.chips(l_g__1, null, null);
dynamic l_ids = HxReflect.field(hxField(this.B, 'ladders'), this.tab);
if ((l_ids != null)) { this.inCard(() { l_gthis.h3(l_gthis.T(hxAdd('ladder.', l_gthis.tab)));
{ dynamic l_g__4 = 0;
dynamic l_g__5 = l_ids.length;
while ((l_g__4 < l_g__5)) { dynamic l_i = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_id = hxGet(l_ids, l_i);
if ((l_i > 0)) { { dynamic l_st = '';
{ dynamic l_g__6 = 0;
dynamic l_g__7 = hxField(l_gthis.B, 'steps');
while ((l_g__6 < l_g__7.length)) { dynamic l_s__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if (((hxGet(l_s__1, 0) == hxGet(l_ids, (l_i - 1))) && (hxGet(l_s__1, 1) == l_id))) { (l_st = HxStd.string(hxGet(l_s__1, 2))); } } }
l_gthis.say(hxAdd('× ', l_st), 13, l_gthis.gold, true, 0, 2); } }
dynamic l_q__7 = l_gthis.by.get(l_id);
dynamic l_ww = l_gthis.w;
dynamic l_xx = l_gthis.x;
dynamic l_k = (0.55 + ((0.45 * (l_i + 1)) / l_ids.length));
(l_gthis.w = (l_ww * l_k));
(l_gthis.x = (l_xx + ((l_ww - l_gthis.w) / 2)));
dynamic l_h = 46.0;
if ((l_gthis.seen(l_h) == true)) { { l_gthis.a.box(l_gthis.x, l_gthis.y, l_gthis.w, l_h, 12, l_gthis.soft);
l_gthis.a.txt(l_gthis.short(l_id), (l_gthis.x + (l_gthis.w / 2)), (l_gthis.y + 15), 15, l_gthis.ink, true, 0, (l_gthis.w - 12));
l_gthis.a.txt(((hxField(l_q__7, 'kind') == 'money') ? l_gthis.money(hxField(l_q__7, 'v')) : hxAdd('≈ ', l_gthis.metric(hxField(l_q__7, 'kind'), hxField(l_q__7, 'v')))), (l_gthis.x + (l_gthis.w / 2)), (l_gthis.y + 33), 12.5, l_gthis.dim, false, 0, (l_gthis.w - 12));
l_gthis.a.spot(l_gthis.x, l_gthis.y, l_gthis.w, l_h, () { (l_gthis.hl = l_id);
l_gthis.jump(hxAdd('ms-', l_id)); }); } }
(l_gthis.w = l_ww);
(l_gthis.x = l_xx);
(l_gthis.y = (l_gthis.y + (l_h + 2))); } }
l_gthis.gap(6); }, null, null, null); }
if ((this.tab == 'dry')) { this.words(hxAdd('💡 ', HxStd.string(this.T('omerHomer')))); }
if ((this.tab == 'money')) { this.words(hxAdd('💡 ', HxStd.string(this.T('moneyNote')))); }
if ((this.tab == 'journey')) { this.words(hxAdd('💡 ', HxStd.string(this.T('journeyNote')))); }
{ dynamic l_g__8 = 0;
dynamic l_g__9 = hxField(this.B, 'units');
while ((l_g__8 < l_g__9.length)) { dynamic l_q__8 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
if ((hxField(l_q__8, 'tab') == this.tab)) { { this.mark(hxAdd('ms-', HxStd.string(hxField(l_q__8, 'id'))));
this.inCard(() { dynamic l_d = l_gthis.un(hxField(l_q__8, 'id'));
dynamic l_vv = l_gthis.value(l_q__8, null);
l_gthis.say(hxGet(l_d, 0), 19, l_gthis.brand, true, (-1), 3);
l_gthis.say(hxField(l_vv, 'main'), 18, l_gthis.ink, true, (-1), 2);
if ((hxField(l_vv, 'sub') != '')) { l_gthis.say(hxField(l_vv, 'sub'), 14, l_gthis.dim, false, (-1), 5); }
l_gthis.say(hxAdd(hxAdd(hxAdd(hxAdd(((l_gthis.a.rtl == true) ? '‏' : '‎'), HxStd.string(hxField(l_q__8, 'o'))), '  '), HxStd.string(hxField(l_q__8, 'tr'))), (((hxField(l_q__8, 'lxx') != '') && !(HxEReg('[α-ωΑ-Ω]', '').match(hxField(l_q__8, 'o')) == true)) ? hxAdd(hxAdd(hxAdd('  ·  ', HxStd.string(l_gthis.T('lxx'))), ': '), HxStd.string(hxField(l_q__8, 'lxx'))) : '')), 15, l_gthis.gold, false, (-1), 5);
if ((hxField(l_q__8, 'rel') != null)) { { dynamic l_r = l_gthis.by.get(hxGet(hxField(l_q__8, 'rel'), 1));
dynamic l_ok = (HxMath.abs((((hxGet(hxField(l_q__8, 'rel'), 0) * hxField(l_r, 'v')) / hxField(l_q__8, 'v')) - 1)) < 0.02);
l_gthis.say(hxAdd(hxAdd(hxAdd(((l_ok == true) ? '= ' : '≈ '), l_gthis.n0(hxGet(hxField(l_q__8, 'rel'), 0))), ' × '), l_gthis.short(hxGet(hxField(l_q__8, 'rel'), 1))), 15, l_gthis.ink, true, (-1), 5); } }
l_gthis.note(hxField(l_vv, 'range'));
l_gthis.words(hxGet(l_d, 2));
if ((hxGet(l_d, 1) != '')) { l_gthis.say(hxAdd(hxAdd(HxStd.string(l_gthis.T('bibles')), ': '), HxStd.string(hxGet(l_d, 1))), 14, l_gthis.dim, null, null, null); }
l_gthis.refs(hxField(l_q__8, 'refs')); }, 0, 14, ((this.hl == hxField(l_q__8, 'id')) ? (-1922757) : 0)); } } } }
this.note(this.T('note'));
this.note(this.T('src')); }
  dynamic pickUnit() { dynamic l_gthis = this;
dynamic l_b = <dynamic>[];
{ dynamic l_g = 0;
dynamic l_g__1 = hxField(this.B, 'tabs');
while ((l_g < l_g__1.length)) { dynamic l_q = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
HxArr.push(l_b, <String, dynamic>{'t': this.T(hxAdd('tab.', HxStd.string(l_q))), 'f': () { dynamic l_g__2 = <dynamic>[];
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(l_gthis.B, 'units');
while ((l_g__3 < l_g__4.length)) { dynamic l_u = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_u, 'tab') == l_q)) { HxArr.push(l_g__2, <String, dynamic>{'t': hxGet(l_gthis.un(hxField(l_u, 'id')), 0), 'f': () { (l_gthis.unit = hxField(l_u, 'id'));
l_gthis.a.shut(); }, 'main': (hxField(l_u, 'id') == l_gthis.unit)}); } } }
dynamic l_c = l_g__2;
l_gthis.a.show('', l_gthis.T(hxAdd('tab.', HxStd.string(l_q))), '', l_c, l_gthis.pickUnit, null); }, 'main': (hxField(this.by.get(this.unit), 'tab') == l_q)}); } }
this.a.show('⚖️', this.T('convUnit'), '', l_b, this.a.shut, null); }
  void nw_kg_Measures(dynamic l_a) { nw_kg_Doc(l_a); }
}
class kg_MeasuresKids extends kg_Measures {
  static dynamic f3(dynamic l_s, dynamic l_x, dynamic l_y) { return HxStringTools.replace(HxStringTools.replace(l_s, '%1', hxAdd('', l_x)), '%2', hxAdd('', l_y)); }
  dynamic begin() { super.begin();
(this.tab = 'long');
(this.qi = 0);
(this.qs = 0);
(this.qp = (-1));
(this.ask = HxStringMap()); }
  dynamic build() { dynamic l_gthis = this;
this.h1(hxAdd('📏 ', HxStd.string(this.T('kTitle'))));
this.words(this.T('kIntro'));
dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
dynamic l_g__2 = hxField(this.B, 'ktabs');
while ((l_g__1 < l_g__2.length)) { dynamic l_q = hxGet(l_g__2, l_g__1);
(l_g__1 = l_g__1 + 1);
HxArr.push(l_g, <String, dynamic>{'t': this.T(hxAdd('ktab.', HxStd.string(l_q))), 'on': (l_q == this.tab), 'f': () { (l_gthis.tab = l_q); }}); } }
this.chips(l_g, 16, null);
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxField(this.B, 'kids');
while ((l_g__3 < l_g__4.length)) { dynamic l_s = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_s, 'tab') == this.tab)) { this.inCard(() { dynamic l_id = hxField(l_s, 'id');
dynamic l_f = hxAdd(hxAdd('ms-c-', l_id), '.jpg');
if ((!(l_gthis.comma() == true) || (l_gthis.p.imgW(l_f) == 0))) { (l_f = hxAdd(hxAdd('ms-', l_id), '.jpg')); }
l_gthis.pic(l_f, 0, 0, 960, 600, 640, null);
l_gthis.say(l_gthis.T(hxAdd(hxAdd('k.', l_id), '.t')), 20, l_gthis.brand, true, null, null);
l_gthis.words(l_gthis.T(hxAdd(hxAdd('k.', l_id), '.x')));
dynamic l_leg = ((l_id == 'body') ? <dynamic>[<dynamic>['finger'], <dynamic>['hand'], <dynamic>['span'], <dynamic>['cubit']] : l_gthis.T(hxAdd(hxAdd('k.', l_id), '.l')));
if ((l_leg != null)) { { dynamic l_g__5 = 0;
dynamic l_g__6 = l_leg.length;
while ((l_g__5 < l_g__6)) { dynamic l_i = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
dynamic l_u = l_gthis.by.get(hxGet(hxGet(l_leg, l_i), 0));
dynamic l_g__7 = <dynamic>[];
{ dynamic l_g__8 = 0;
dynamic l_g__9 = <dynamic>[((hxField(l_u, 'kind') == 'money') ? '' : hxAdd('≈ ', l_gthis.metric(hxField(l_u, 'kind'), hxField(l_u, 'v')))), ((hxField(hxGet(l_leg, l_i), 'length') > 1) ? hxGet(hxGet(l_leg, l_i), 1) : '')];
while ((l_g__8 < l_g__9.length)) { dynamic l_v = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
if (((l_v != '') && (l_v != null))) { HxArr.push(l_g__7, l_v); } } }
dynamic l_e = l_g__7;
l_gthis.say(hxAdd(hxAdd(hxAdd(hxAdd((l_i + 1), '.  '), l_gthis.short(hxGet(hxGet(l_leg, l_i), 0))), ' · '), HxArr.join(l_e, ' · ')), 16, l_gthis.ink, true, (-1), 5); } } }
if ((l_id == 'body')) { l_gthis.say(hxAdd('✋ ', HxStd.string(l_gthis.T('k.body.task'))), 16, l_gthis.gold, true, null, null); }
l_gthis.refs(hxField(l_s, 'refs'));
if ((hxField(l_s, 'a') != null)) { { l_gthis.rule();
l_gthis.say(((l_gthis.T('remember') != null) ? l_gthis.T('remember') : l_gthis.T('guess')), 15, l_gthis.gold, true, null, null);
l_gthis.say(l_gthis.T(hxAdd(hxAdd('k.', l_id), '.t')), 17, l_gthis.ink, true, null, null);
l_gthis.answers(l_gthis.T(hxAdd(hxAdd('k.', l_id), '.o')), hxField(l_s, 'a'), ((l_gthis.ask.exists(l_id) == true) ? l_gthis.ask.get(l_id) : (-1)), (dynamic l_i__1) { l_gthis.ask.set(l_id, l_i__1);
l_gthis.a.sound(((l_i__1 == hxField(l_s, 'a')) ? 'good' : 'miss'), null); });
if ((l_gthis.ask.exists(l_id) == true)) { { dynamic l_nq = l_gthis.T('notQuite');
dynamic l_r = HxEReg('^[^.。!！।]*[.。!！।]', '');
l_gthis.say(((l_gthis.ask.get(l_id) == hxField(l_s, 'a')) ? l_gthis.T('right') : ((l_r.match(l_nq) == true) ? l_r.matched(0) : l_nq)), 16, ((l_gthis.ask.get(l_id) == hxField(l_s, 'a')) ? (-13726889) : (-4179669)), true, null, null); } } } } }, 0, 16, null); } } }
dynamic l_Q = hxField(this.B, 'quiz');
this.inCard(() { l_gthis.h2(hxAdd('🥷 ', HxStd.string(l_gthis.T('qTitle'))));
if ((l_gthis.qi >= l_Q.length)) { { l_gthis.say(kg_MeasuresKids.f3(l_gthis.T('qScore'), l_gthis.qs, l_Q.length), 20, l_gthis.brand, true, null, null);
l_gthis.button(l_gthis.T('qAgain'), () { (l_gthis.qi = (l_gthis.qs = 0));
(l_gthis.qp = (-1)); }, true, null);
return null; } }
dynamic l_sp = l_gthis.T(hxField(hxGet(l_Q, l_gthis.qi), 'k'));
l_gthis.say(hxAdd(hxAdd(hxAdd(hxAdd((l_gthis.qi + 1), ' / '), l_Q.length), ' · '), HxStd.string(hxGet(l_sp, 0))), 17, l_gthis.ink, true, null, null);
l_gthis.answers(hxGet(l_sp, 1), hxField(hxGet(l_Q, l_gthis.qi), 'a'), l_gthis.qp, (dynamic l_i__2) { (l_gthis.qp = l_i__2);
if ((l_i__2 == hxField(hxGet(l_Q, l_gthis.qi), 'a'))) { hxPost(l_gthis.qs, l_gthis.qs = l_gthis.qs + 1); }
l_gthis.a.sound(((l_i__2 == hxField(hxGet(l_Q, l_gthis.qi), 'a')) ? 'good' : 'miss'), null);
if (((l_gthis.qi == (l_Q.length - 1)) && (l_gthis.qs == l_Q.length))) { { l_gthis.a.confetti();
l_gthis.a.sound('success', null); } } });
if ((l_gthis.qp >= 0)) { l_gthis.button(hxAdd(HxStd.string(l_gthis.T('qNext')), ((l_gthis.a.rtl == true) ? ' ←' : ' →')), () { hxPost(l_gthis.qi, l_gthis.qi = l_gthis.qi + 1);
(l_gthis.qp = (-1)); }, true, null); } }, 0, 16, (-1922757));
this.button(hxAdd('🖨 ', HxStd.string(this.T('print'))), () { dynamic l_gthis__1 = l_gthis.p;
dynamic l_value = hxAdd('📏 ', HxStd.string(l_gthis.T('printTitle')));
dynamic l_value__1 = <dynamic>[hxAdd(hxAdd(hxAdd(HxStd.string(l_gthis.T('printName')), ': ______________________   '), HxStd.string(l_gthis.T('printDate'))), ': ____________'), l_gthis.T('printHow')];
dynamic l_g__10 = <dynamic>[];
{ { dynamic l_inlarr_0 = 'finger';
dynamic l_inlarr_1 = 'hand';
dynamic l_inlarr_2 = 'span';
dynamic l_inlarr_3 = 'cubit';
dynamic l_id__1 = l_inlarr_0;
HxArr.push(l_g__10, hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(1, '. '), l_gthis.short(l_id__1)), ':   ________ '), HxStd.string(l_gthis.T('cm'))), '    (≈ '), l_gthis.metric('len', hxField(l_gthis.by.get(l_id__1), 'v'))), ')')); }
{ dynamic l_inlarr_0__1 = 'finger';
dynamic l_inlarr_1__1 = 'hand';
dynamic l_inlarr_2__1 = 'span';
dynamic l_inlarr_3__1 = 'cubit';
dynamic l_id__2 = l_inlarr_1__1;
HxArr.push(l_g__10, hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(2, '. '), l_gthis.short(l_id__2)), ':   ________ '), HxStd.string(l_gthis.T('cm'))), '    (≈ '), l_gthis.metric('len', hxField(l_gthis.by.get(l_id__2), 'v'))), ')')); }
{ dynamic l_inlarr_0__2 = 'finger';
dynamic l_inlarr_1__2 = 'hand';
dynamic l_inlarr_2__2 = 'span';
dynamic l_inlarr_3__2 = 'cubit';
dynamic l_id__3 = l_inlarr_2__2;
HxArr.push(l_g__10, hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(3, '. '), l_gthis.short(l_id__3)), ':   ________ '), HxStd.string(l_gthis.T('cm'))), '    (≈ '), l_gthis.metric('len', hxField(l_gthis.by.get(l_id__3), 'v'))), ')')); }
{ dynamic l_inlarr_0__3 = 'finger';
dynamic l_inlarr_1__3 = 'hand';
dynamic l_inlarr_2__3 = 'span';
dynamic l_inlarr_3__3 = 'cubit';
dynamic l_id__4 = l_inlarr_3__3;
HxArr.push(l_g__10, hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(hxAdd(4, '. '), l_gthis.short(l_id__4)), ':   ________ '), HxStd.string(l_gthis.T('cm'))), '    (≈ '), l_gthis.metric('len', hxField(l_gthis.by.get(l_id__4), 'v'))), ')')); } }
l_gthis__1.call('print', HxJsonPrinter.print(<String, dynamic>{'title': l_value, 'pic': 'ms-body.jpg', 'lines': HxArr.concat(HxArr.concat(l_value__1, l_g__10), <dynamic>[hxAdd(HxStd.string(l_gthis.T('printHeight')), ' ________')])}, null, null)); }, null, null);
this.note(this.T('src')); }
  dynamic answers(dynamic l_l, dynamic l_right, dynamic l_got, dynamic l_f) { dynamic l_g = 0;
dynamic l_g__1 = l_l.length;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_h = kg_U.max(46, (this.p.para(hxGet(l_l, l_i), 0, 0, (this.w - 30), (16 * this.fs), this.ink, true, 0, false) + 22));
if ((this.seen(l_h) == true)) { { this.a.box(this.x, this.y, this.w, l_h, 12, (((l_got >= 0) && (l_i == l_right)) ? (-13726889) : ((l_got == l_i) ? (-4179669) : this.soft)));
this.p.para(hxGet(l_l, l_i), (this.x + 15), (this.y + 11), (this.w - 30), (16 * this.fs), (((l_got >= 0) && ((l_i == l_right) || (l_i == l_got))) ? (-1) : this.ink), true, 0, true);
if ((l_got < 0)) { this.a.spot(this.x, this.y, this.w, l_h, () { l_f(l_i); }); } } }
(this.y = (this.y + (l_h + 8))); } }
  void nw_kg_MeasuresKids(dynamic l_a) { nw_kg_Measures(l_a); }
}
class kg_Games {
  static dynamic L3 = <dynamic>['easy', 'medium', 'hard'];
  static dynamic all = <dynamic>[<String, dynamic>{'id': 'chess', 'icon': '♟️', 'name': 'Holy War (Chess)', 'blurb': 'Chess: the side of good against the side of evil', 'levels': kg_Games.L3, 'make': (dynamic l_a) { return (kg_Chess()..nw_kg_Chess(l_a)); }}, <String, dynamic>{'id': 'c4', 'icon': '🍞', 'name': 'Loaves and Fishes', 'blurb': 'Four in a row: the computer, a friend, or online', 'levels': kg_Games.L3, 'make': (dynamic l_a__1) { return (kg_C4()..nw_kg_C4(l_a__1)); }}, <String, dynamic>{'id': 'checkers', 'icon': '⛀', 'name': 'Checkers', 'blurb': 'Jump, take and be crowned king', 'levels': kg_Games.L3, 'make': (dynamic l_a__2) { return (kg_CK()..nw_kg_CK(l_a__2)); }}, <String, dynamic>{'id': 'mancala', 'icon': '🌰', 'name': 'Mancala', 'blurb': 'Sow the seeds and fill your store: an old game of Bible lands', 'levels': kg_Games.L3, 'make': (dynamic l_a__3) { return (kg_MC()..nw_kg_MC(l_a__3)); }}, <String, dynamic>{'id': 'morris', 'icon': '⚪', 'name': 'Nine Men’s Morris', 'blurb': 'Make rows of three: one of the oldest games in the world', 'levels': kg_Games.L3, 'make': (dynamic l_a__4) { return (kg_NM()..nw_kg_NM(l_a__4)); }}, <String, dynamic>{'id': 'ttt', 'icon': '🐟', 'name': 'Fish & Dove', 'blurb': 'Three in a row: play the computer or a friend', 'levels': kg_Games.L3, 'make': (dynamic l_a__5) { return (kg_TT()..nw_kg_TT(l_a__5)); }}, <String, dynamic>{'id': 'sudoku', 'icon': '🧮', 'name': 'Sudoku', 'blurb': 'Fill the grid with 1 to 9: four levels, up to Ultra Hard', 'levels': <dynamic>['easy', 'medium', 'hard', 'ultra'], 'make': (dynamic l_a__6) { return (kg_Sudoku()..nw_kg_Sudoku(l_a__6, null, null)); }}, <String, dynamic>{'id': 'seek', 'icon': '🔍', 'name': 'Word Seek', 'blurb': 'Find hidden Bible words in the grid', 'levels': kg_Games.L3, 'make': (dynamic l_a__7) { return (kg_Seek()..nw_kg_Seek(l_a__7, null, null)); }}, <String, dynamic>{'id': 'crossword', 'icon': '✏️', 'name': 'Bible Crossword', 'blurb': 'A brand-new crossword with Bible clues every time', 'levels': kg_Games.L3, 'make': (dynamic l_a__8) { return (kg_Cross()..nw_kg_Cross(l_a__8, null, null)); }}, <String, dynamic>{'id': 'verse', 'icon': '📜', 'name': 'Verse Builder', 'blurb': 'Put the words of a memory verse back in order', 'levels': kg_Games.L3, 'make': (dynamic l_a__9) { return (kg_VerseB()..nw_kg_VerseB(l_a__9, null, null)); }}, <String, dynamic>{'id': 'timeline', 'icon': '⏳', 'name': 'Bible Timeline', 'blurb': 'Put Bible events in order, from Creation to Pentecost', 'levels': kg_Games.L3, 'make': (dynamic l_a__10) { return (kg_Timeline()..nw_kg_Timeline(l_a__10, null, null)); }}, <String, dynamic>{'id': 'books', 'icon': '📚', 'name': 'Books of the Bible Race', 'blurb': 'Old or New Testament? Race the clock', 'levels': kg_Games.L3, 'make': (dynamic l_a__11) { return (kg_Books()..nw_kg_Books(l_a__11, null, null)); }}, <String, dynamic>{'id': 'memory', 'icon': '🃏', 'name': 'Memory Match Master', 'blurb': 'Match saints with symbols, people with stories', 'levels': kg_Games.L3, 'make': (dynamic l_a__12) { return (kg_Memory()..nw_kg_Memory(l_a__12, null, null)); }}, <String, dynamic>{'id': 'whoami', 'icon': '❓', 'name': 'Who Am I?', 'blurb': 'Read the clues and guess the Bible person', 'levels': kg_Games.L3, 'make': (dynamic l_a__13) { return (kg_WhoAmI()..nw_kg_WhoAmI(l_a__13, null, null)); }}, <String, dynamic>{'id': 'icons', 'icon': '🖼️', 'name': 'Icon Detective', 'blurb': 'Recognise saints in icons by their symbols', 'levels': kg_Games.L3, 'make': (dynamic l_a__14) { return (kg_Icons()..nw_kg_Icons(l_a__14, null, null)); }}, <String, dynamic>{'id': 'hunt', 'icon': '🔤', 'name': 'Word Hunt', 'blurb': 'Find words in a grid of letters, alone or against a friend', 'levels': kg_Games.L3, 'langs': <dynamic>['en'], 'make': (dynamic l_a__15) { return (kg_HuntG()..nw_kg_HuntG(l_a__15)); }}, <String, dynamic>{'id': 'sudokurace', 'icon': '⏱️', 'name': 'Sudoku Race', 'blurb': 'The same Sudoku for two, timed: who solves it first?', 'levels': kg_Games.L3, 'make': (dynamic l_a__16) { return kg_Race.of(l_a__16, 'sudokurace'); }}, <String, dynamic>{'id': 'xwrace', 'icon': '⏱️', 'name': 'Crossword Race', 'blurb': 'The same crossword for two, timed: who fills it in first?', 'levels': kg_Games.L3, 'make': (dynamic l_a__17) { return kg_Race.of(l_a__17, 'xwrace'); }}, <String, dynamic>{'id': 'seekrace', 'icon': '🔍', 'name': 'Word Seek Race', 'blurb': 'The same hidden words for two: who finds them all first?', 'levels': kg_Games.L3, 'make': (dynamic l_a__18) { return kg_Race.of(l_a__18, 'seekrace'); }}, <String, dynamic>{'id': 'verserace', 'icon': '📜', 'name': 'Verse Race', 'blurb': 'The same memory verses for two: who puts them back in order first?', 'levels': kg_Games.L3, 'make': (dynamic l_a__19) { return kg_Race.of(l_a__19, 'verserace'); }}, <String, dynamic>{'id': 'tavli', 'icon': '🎲', 'name': 'Tavli (backgammon)', 'blurb': 'Race your checkers home: the game of Greek and Arab homes', 'levels': kg_Games.L3, 'make': (dynamic l_a__20) { return (kg_TV()..nw_kg_TV(l_a__20)); }}, <String, dynamic>{'id': 'duel', 'icon': '⚔️', 'name': 'Quiz Duel', 'blurb': 'Who knows the Bible best? Play the computer or a friend', 'levels': kg_Games.L3, 'make': (dynamic l_a__21) { return (kg_Duel()..nw_kg_Duel(l_a__21)); }}, <String, dynamic>{'id': 'whoami2', 'icon': '❓', 'name': 'Who Am I? for two', 'blurb': 'Guess your friend’s secret Bible person with yes-or-no questions', 'levels': <dynamic>[], 'make': (dynamic l_a__22) { return (kg_WhoTwo()..nw_kg_WhoTwo(l_a__22)); }}, <String, dynamic>{'id': 'words', 'icon': '🧩', 'name': 'Word Builder', 'blurb': 'Build English words on the board: against the computer, or 2 to 4 players', 'levels': kg_Games.L3, 'langs': <dynamic>['en'], 'make': (dynamic l_a__23) { return (kg_WordB()..nw_kg_WordB(l_a__23)); }}, <String, dynamic>{'id': 'solitaire', 'icon': '🃏', 'name': 'Solitaire', 'blurb': 'Bible Tiles (Mahjong) or Bible Cards: you choose', 'levels': kg_Games.L3, 'make': (dynamic l_a__24) { return (kg_SolitaireG()..nw_kg_SolitaireG(l_a__24)); }}, <String, dynamic>{'id': 'puzzle', 'icon': '🧩', 'name': 'Picture Puzzle', 'blurb': 'Put the picture back together', 'levels': kg_Games.L3, 'make': (dynamic l_a__25) { return (kg_Pic()..nw_kg_Pic(l_a__25, null, null)); }}, <String, dynamic>{'id': 'diff', 'icon': '🔎', 'name': 'Spot the Difference', 'blurb': 'Find what has changed between two pictures', 'levels': kg_Games.L3, 'make': (dynamic l_a__26) { return (kg_Diff()..nw_kg_Diff(l_a__26, null, null)); }}, <String, dynamic>{'id': 'manna', 'icon': '🍞', 'name': 'Manna from Heaven', 'blurb': 'Gather God’s bread in the desert, but only what you need', 'levels': kg_Games.L3, 'make': (dynamic l_a__27) { return (kg_Manna()..nw_kg_Manna(l_a__27)); }}, <String, dynamic>{'id': 'jonah', 'icon': '⛵', 'name': 'Jonah’s Voyage', 'blurb': 'Sail through the storm and out of the great fish', 'levels': kg_Games.L3, 'make': (dynamic l_a__28) { return (kg_Jonah()..nw_kg_Jonah(l_a__28)); }}, <String, dynamic>{'id': 'twobytwo', 'icon': '🐾', 'name': 'Two by Two', 'blurb': 'Send the animals into the ark in pairs', 'levels': kg_Games.L3, 'make': (dynamic l_a__29) { return (kg_Two()..nw_kg_Two(l_a__29)); }}, <String, dynamic>{'id': 'journey', 'icon': '🏛️', 'name': 'Journey to Jerusalem', 'blurb': 'Board game for 1–4 players: climb the ladders of good deeds, beware the serpents, and reach the Temple', 'levels': kg_Games.L3, 'make': (dynamic l_a__30) { return (kg_Journey()..nw_kg_Journey(l_a__30)); }}, <String, dynamic>{'id': 'paul', 'icon': '🗺️', 'name': 'Paul’s Journeys', 'blurb': 'Read the verses from Acts and follow Saint Paul across the Great Sea', 'levels': kg_Games.L3, 'make': (dynamic l_a__31) { return (kg_Paul()..nw_kg_Paul(l_a__31)); }}, <String, dynamic>{'id': 'sail', 'icon': '⛵', 'name': 'In the Footsteps of Saint Paul', 'blurb': 'Sail with Saint Paul through wind and storm, from harbour to harbour', 'levels': <dynamic>[], 'make': (dynamic l_a__32) { return (kg_Sail()..nw_kg_Sail(l_a__32)); }}, <String, dynamic>{'id': 'tower', 'icon': '🗼', 'name': 'Control Tower', 'blurb': 'Lead every plane safely to the runway, and keep them apart', 'levels': <dynamic>[], 'make': (dynamic l_a__33) { return (kg_Tower()..nw_kg_Tower(l_a__33)); }}];
  static dynamic find(dynamic l_id) { { dynamic l_g = 0;
dynamic l_g__1 = kg_Games.all;
while ((l_g < l_g__1.length)) { dynamic l_g__2 = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((hxField(l_g__2, 'id') == l_id)) { return l_g__2; } } }
{ dynamic l_g__3 = 0;
dynamic l_g__4 = kg_Games.pages;
while ((l_g__3 < l_g__4.length)) { dynamic l_g__5 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
if ((hxField(l_g__5, 'id') == l_id)) { return l_g__5; } } }
return null; }
  static dynamic pages = <dynamic>[<String, dynamic>{'id': 'helps', 'icon': '🕯️', 'name': 'Daily Helps', 'blurb': '', 'levels': <dynamic>[], 'page': true, 'make': (dynamic l_a) { return (kg_Helps()..nw_kg_Helps(l_a)); }}, <String, dynamic>{'id': 'atlas', 'icon': '🗺️', 'name': 'Living Atlas', 'blurb': '', 'levels': <dynamic>[], 'page': true, 'make': (dynamic l_a__1) { return (kg_Atlas()..nw_kg_Atlas(l_a__1)); }}, <String, dynamic>{'id': 'alphabet', 'icon': '𐤀', 'name': 'The alphabet of the Bible lands', 'blurb': '', 'levels': <dynamic>[], 'page': true, 'make': (dynamic l_a__2) { return (kg_Alphabet()..nw_kg_Alphabet(l_a__2)); }}, <String, dynamic>{'id': 'measures', 'icon': '⚖️', 'name': 'Measures and money in the Bible', 'blurb': '', 'levels': <dynamic>[], 'page': true, 'make': (dynamic l_a__3) { return (kg_Measures()..nw_kg_Measures(l_a__3)); }}, <String, dynamic>{'id': 'measures-kids', 'icon': '📏', 'name': 'How big? How long? How heavy?', 'blurb': '', 'levels': <dynamic>[], 'page': true, 'make': (dynamic l_a__4) { return (kg_MeasuresKids()..nw_kg_MeasuresKids(l_a__4)); }}];
}
class kg_DayPick {
  dynamic a;
  dynamic title;
  dynamic y = 0;
  dynamic m = 0;
  dynamic d = 0;
  dynamic f;
  dynamic days() { return hxGet(<dynamic>[31, (((hxMod(this.y, 4) == 0) && ((hxMod(this.y, 100) != 0) || (hxMod(this.y, 400) == 0))) ? 29 : 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31], (this.m - 1)); }
  dynamic show() { dynamic l_gthis = this;
this.a.show('📅', this.title, '', <dynamic>[<String, dynamic>{'t': hxAdd('✓ ', this.a.T('Save', null)), 'f': () { l_gthis.a.shut();
dynamic l_n = l_gthis.m;
dynamic l_n__1 = l_gthis.d;
l_gthis.f(hxAdd(hxAdd(hxAdd(hxAdd(l_gthis.y, '-'), ((l_n < 10) ? hxAdd('0', l_n) : hxAdd('', l_n))), '-'), ((l_n__1 < 10) ? hxAdd('0', l_n__1) : hxAdd('', l_n__1)))); }, 'main': true}, <String, dynamic>{'t': this.a.T('Not now', null), 'f': () { l_gthis.a.shut();
l_gthis.f(''); }, 'main': false}], () { l_gthis.f(''); }, <String, dynamic>{'h': 176, 'd': (dynamic l_x, dynamic l_yy, dynamic l_w) { dynamic l_n__2 = l_gthis.m;
dynamic l_nm_0 = l_gthis.a.p.call('date', hxAdd(hxAdd(hxAdd(l_gthis.y, '-'), ((l_n__2 < 10) ? hxAdd('0', l_n__2) : hxAdd('', l_n__2))), '-15|month'));
dynamic l_nm_1 = hxAdd('', l_gthis.d);
dynamic l_nm_2 = hxAdd('', l_gthis.y);
{ dynamic l_g = 0;
while ((l_g < 3)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_r = (l_yy + (l_i * 58));
dynamic l_v = hxGet(<dynamic>[1, 0, 2], l_i);
dynamic l_s = ((l_v == 0) ? l_nm_0 : ((l_v == 1) ? l_nm_1 : l_nm_2));
if ((l_s == '')) { (l_s = hxAdd('', l_gthis.m)); }
l_gthis.a.btn('−', l_x, l_r, 56, 48, () { l_gthis.ch(l_v, (-1)); }, false, null);
l_gthis.a.btn('＋', ((l_x + l_w) - 56), l_r, 56, 48, () { l_gthis.ch(l_v, 1); }, false, null);
l_gthis.a.txt(l_s, (l_x + (l_w / 2)), (l_r + 24), 21, (-14016707), true, 0, (l_w - 130)); } } }}); }
  dynamic ch(dynamic l_v, dynamic l_n) { if ((l_v == 0)) { { (this.m = (this.m + l_n));
if ((this.m < 1)) { (this.m = 12); }
if ((this.m > 12)) { (this.m = 1); } } } else { if ((l_v == 2)) { (this.y = (this.y + l_n)); } else { { (this.d = (this.d + l_n));
if ((this.d < 1)) { (this.d = this.days()); }
if ((this.d > this.days())) { (this.d = 1); } } } }
if ((this.d > this.days())) { (this.d = this.days()); }
this.a.touch(); }
  void nw_kg_DayPick(dynamic l_a, dynamic l_title, dynamic l_was, dynamic l_f) { (this.a = l_a);
(this.title = l_title);
(this.f = l_f);
dynamic l_q = HxStr.split(l_was, '-');
(this.y = HxStd.parseInt(hxGet(l_q, 0)));
(this.m = HxStd.parseInt(hxGet(l_q, 1)));
(this.d = HxStd.parseInt(hxGet(l_q, 2))); }
}
class kg_Job {
  dynamic f;
  dynamic done = false;
  dynamic run() { try { { this.f(); } } catch (l_g) { { dynamic l_e = l_g;
HxLog.trace(l_e, <String, dynamic>{'fileName': 'src/kg/Job.hx', 'lineNumber': 3, 'className': 'kg.Job', 'methodName': 'run'}); } }
(this.done = true); }
  void nw_kg_Job(dynamic l_f) { (this.f = l_f); }
}
class kg_Main {
  static dynamic main() {  }
}
class kg_Got implements kg_Answer {
  dynamic f;
  dynamic got(dynamic l_s, dynamic l_b) { this.f(l_s, l_b); }
  void nw_kg_Got(dynamic l_f) { (this.f = l_f); }
}
abstract class kg_Keep {
  dynamic get(dynamic k);
  dynamic set(dynamic k, dynamic v);
}
class kg_Old {
  static dynamic parse(dynamic l_s) { if (((l_s == null) || (l_s == ''))) { return null; }
try { { return HxJsonParser(l_s).doParse(); } } catch (l_g) { { return null; } } }
  static dynamic take(dynamic l_web, dynamic l_mine, dynamic l_k) { dynamic l_W = <dynamic>[kg_Old.parse(l_web)];
dynamic l_M = kg_Old.parse(l_mine);
if ((hxGet(l_W, 0) == null)) { (hxSet(l_W, 0, <String, dynamic>{})); }
if ((l_M == null)) { (l_M = <String, dynamic>{}); }
dynamic l_w; l_w = (dynamic l_n) { return kg_Old.parse(HxReflect.field(hxGet(l_W, 0), l_n)); };
dynamic l_nz; l_nz = (dynamic l_s) { if ((l_s == null)) { return ''; } else { return l_s; } };
{ { dynamic l_t = l_w('kjt_games_trophies');
if ((l_t != null)) { { dynamic l_g = 0;
dynamic l_g__1 = HxReflect.fields(l_t);
while ((l_g < l_g__1.length)) { dynamic l_g__2 = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
dynamic l_v = HxStd.parseInt(HxStd.string(HxReflect.field(l_t, l_g__2)));
dynamic l_o = HxStd.parseInt(l_nz(l_k.get(hxAdd('trophy.', l_g__2))));
if (((((l_v != null) && (l_v > 0)) && (l_v <= 3)) && ((l_o == null) || (l_v > l_o)))) { l_k.set(hxAdd('trophy.', l_g__2), hxAdd('', l_v)); } } } } }
{ dynamic l_t__1 = hxField(l_M, 'trophies');
if ((l_t__1 != null)) { { dynamic l_g__3 = 0;
dynamic l_g__4 = HxReflect.fields(l_t__1);
while ((l_g__3 < l_g__4.length)) { dynamic l_g__5 = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_v__1 = HxStd.parseInt(HxStd.string(HxReflect.field(l_t__1, l_g__5)));
dynamic l_o__1 = HxStd.parseInt(l_nz(l_k.get(hxAdd('trophy.', l_g__5))));
if (((((l_v__1 != null) && (l_v__1 > 0)) && (l_v__1 <= 3)) && ((l_o__1 == null) || (l_v__1 > l_o__1)))) { l_k.set(hxAdd('trophy.', l_g__5), hxAdd('', l_v__1)); } } } } } }
{ dynamic l_g__6 = 0;
dynamic l_g__7 = <dynamic>[l_w('kjt_games_best'), hxField(l_M, 'best')];
while ((l_g__6 < l_g__7.length)) { dynamic l_t__2 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
if ((l_t__2 != null)) { { dynamic l_g__8 = 0;
dynamic l_g__9 = HxReflect.fields(l_t__2);
while ((l_g__8 < l_g__9.length)) { dynamic l_g__10 = hxGet(l_g__9, l_g__8);
(l_g__8 = l_g__8 + 1);
dynamic l_a = HxStr.split(l_g__10, ':');
if ((l_a.length != 2)) { continue; }
dynamic l_v__2 = HxStd.parseFloat(HxStd.string(HxReflect.field(l_t__2, l_g__10)));
dynamic l_n__1 = hxAdd(hxAdd(hxAdd('best.', hxGet(l_a, 0)), '.'), hxGet(l_a, 1));
dynamic l_o__2 = HxStd.parseFloat(l_nz(l_k.get(l_n__1)));
if ((HxMath.isNaN(l_v__2) == true)) { continue; }
dynamic l_low = (HxArr.indexOf(<dynamic>['sudoku', 'seek', 'twobytwo', 'memory', 'timeline', 'puzzle', 'diff', 'books', 'verse', 'solitaire-tiles', 'solitaire-cards'], hxGet(l_a, 0), null) >= 0);
if (((HxMath.isNaN(l_o__2) == true) || (((l_low == true) ? (l_v__2 < l_o__2) : (l_v__2 > l_o__2)) == true))) { l_k.set(l_n__1, HxStd.string(l_v__2)); } } } } } }
{ { dynamic l_n__2 = 'sail';
dynamic l_v__3 = l_w(hxAdd('kjt_games_', l_n__2));
if (((l_v__3 != null) && (l_nz(l_k.get(hxAdd('g.', l_n__2))) == ''))) { l_k.set(hxAdd('g.', l_n__2), HxJsonPrinter.print(l_v__3, null, null)); } }
{ dynamic l_n__3 = 'tower';
dynamic l_v__4 = l_w(hxAdd('kjt_games_', l_n__3));
if (((l_v__4 != null) && (l_nz(l_k.get(hxAdd('g.', l_n__3))) == ''))) { l_k.set(hxAdd('g.', l_n__3), HxJsonPrinter.print(l_v__4, null, null)); } }
{ dynamic l_n__4 = 'chess_save';
dynamic l_v__5 = l_w(hxAdd('kjt_games_', l_n__4));
if (((l_v__5 != null) && (l_nz(l_k.get(hxAdd('g.', l_n__4))) == ''))) { l_k.set(hxAdd('g.', l_n__4), HxJsonPrinter.print(l_v__5, null, null)); } } }
{ dynamic l_g__11 = 0;
dynamic l_g__12 = HxReflect.fields(hxGet(l_W, 0));
while ((l_g__11 < l_g__12.length)) { dynamic l_f = hxGet(l_g__12, l_g__11);
(l_g__11 = l_g__11 + 1);
if ((HxStr.indexOf(l_f, 'kjt_games_mp_', null) == 0)) { { dynamic l_v__6 = l_w(l_f);
if ((((l_v__6 != null) && (hxField(l_v__6, 'code') != null)) && (l_nz(l_k.get(hxAdd('g.', HxStr.substr(l_f, 10, null)))) == ''))) { l_k.set(hxAdd('g.', HxStr.substr(l_f, 10, null)), HxJsonPrinter.print(l_v__6, null, null)); } } } } }
dynamic l_p = l_w('kjt_games_paul_done');
if ((l_p != null)) { { { dynamic l_v__7 = HxReflect.field(l_p, hxAdd('', 0));
if (((l_v__7 != null) && (HxStd.string(l_v__7) != '0'))) { l_k.set(hxAdd('paul.', 0), '1'); } }
{ dynamic l_v__8 = HxReflect.field(l_p, hxAdd('', 1));
if (((l_v__8 != null) && (HxStd.string(l_v__8) != '0'))) { l_k.set(hxAdd('paul.', 1), '1'); } }
{ dynamic l_v__9 = HxReflect.field(l_p, hxAdd('', 2));
if (((l_v__9 != null) && (HxStd.string(l_v__9) != '0'))) { l_k.set(hxAdd('paul.', 2), '1'); } }
{ dynamic l_v__10 = HxReflect.field(l_p, hxAdd('', 3));
if (((l_v__10 != null) && (HxStd.string(l_v__10) != '0'))) { l_k.set(hxAdd('paul.', 3), '1'); } } } }
dynamic l_nm = l_w('kjt_games_myname');
if (((l_nm != null) && (l_nz(l_k.get('myname')) == ''))) { l_k.set('myname', HxStd.string(l_nm)); }
dynamic l_h = l_w('kjt_daily_helps_v1');
if ((l_h != null)) { { HxReflect.deleteField(l_h, 'agenda');
if ((l_nz(l_k.get('helps')) == '')) { l_k.set('helps', HxJsonPrinter.print(l_h, null, null)); } } } }
}
abstract class kg_Pen {
  dynamic save();
  dynamic restore();
  dynamic move(dynamic x, dynamic y);
  dynamic turn(dynamic a);
  dynamic scale(dynamic x, dynamic y);
  dynamic alpha(dynamic a);
  dynamic begin();
  dynamic to(dynamic x, dynamic y);
  dynamic line(dynamic x, dynamic y);
  dynamic quad(dynamic cx, dynamic cy, dynamic x, dynamic y);
  dynamic curve(dynamic ax, dynamic ay, dynamic bx, dynamic by, dynamic x, dynamic y);
  dynamic arc(dynamic x, dynamic y, dynamic rx, dynamic ry, dynamic a0, dynamic a1);
  dynamic close();
  dynamic round(dynamic x, dynamic y, dynamic w, dynamic h, dynamic r);
  dynamic clip(dynamic evenOdd);
  dynamic fill(dynamic c, dynamic evenOdd);
  dynamic stroke(dynamic c, dynamic w);
  dynamic grad(dynamic radial, dynamic x0, dynamic y0, dynamic x1, dynamic y1, dynamic cols, dynamic stops, dynamic evenOdd);
  dynamic text(dynamic s, dynamic x, dynamic y, dynamic size, dynamic c, dynamic bold, dynamic al, dynamic halo, dynamic haloW);
  dynamic width(dynamic s, dynamic size, dynamic bold);
  dynamic para(dynamic s, dynamic x, dynamic y, dynamic w, dynamic size, dynamic c, dynamic bold, dynamic al, dynamic show);
  dynamic img(dynamic name, dynamic sx, dynamic sy, dynamic sw, dynamic sh, dynamic x, dynamic y, dynamic w, dynamic h);
  dynamic imgW(dynamic name);
  dynamic imgH(dynamic name);
  dynamic layer(dynamic name, dynamic w, dynamic h);
  dynamic layerEnd();
  dynamic drop(dynamic name);
  dynamic play(dynamic name, dynamic vol);
  dynamic loop(dynamic name, dynamic vol);
  dynamic still();
  dynamic get(dynamic key);
  dynamic set(dynamic key, dynamic v);
  dynamic tr(dynamic s);
  dynamic lang();
  dynamic data(dynamic name);
  dynamic verse(dynamic book, dynamic ch, dynamic a, dynamic b);
  dynamic exit();
  dynamic playing(dynamic on);
  dynamic share(dynamic s);
  dynamic http(dynamic url, dynamic body, dynamic done);
  dynamic write(dynamic title, dynamic was, dynamic max, dynamic multi, dynamic done);
  dynamic call(dynamic what, dynamic arg);
  dynamic job(dynamic j);
}
class kg_Ask {
  dynamic a;
  dynamic q;
  dynamic an;
  dynamic right;
  dynamic got = (-1);
  dynamic off = <dynamic>[];
  dynamic done;
  dynamic left = 0.0;
  dynamic lock = false;
  dynamic step(dynamic l_dt) { if ((((this.left > 0) && (this.got < 0)) && !(this.lock == true))) { { dynamic l_o = hxInt(this.left);
(this.left = (this.left - l_dt));
if ((this.left <= 0)) { { (this.left = 0);
this.choose(99); } } else { if ((hxInt(this.left) != l_o)) { { if ((this.left < 5)) { this.a.sound('tap', 0.5); }
return true; } } } } }
return false; }
  dynamic choose(dynamic l_i) { dynamic l_gthis = this;
if ((this.got >= 0)) { return null; }
(this.got = l_i);
dynamic l_k = ((l_i < this.an.length) && (hxGet(this.an, l_i) == this.right));
this.a.sound(((l_k == true) ? 'good' : 'miss'), null);
this.a.after(((l_k == true) ? 1.1 : 2), () { l_gthis.done(l_k); }); }
  dynamic draw(dynamic l_x, dynamic l_y, dynamic l_w, dynamic l_h) { dynamic l_gthis = this;
dynamic l_p = this.a.p;
dynamic l_wide = ((l_w > 640) && (l_h < 420));
dynamic l_n = this.an.length;
dynamic l_bh = ((l_wide == true) ? 54.0 : kg_U.min(64, (((l_h * 0.6) / l_n) - 8)));
dynamic l_rows = ((l_wide == true) ? HxMath.ceil((l_n / 2)) : l_n);
dynamic l_ah = (l_rows * (l_bh + 9));
dynamic l_qh = ((l_h - l_ah) - 14);
dynamic l_sz = 23.0;
dynamic l_ph = l_p.para(this.q, 0, 0, (l_w - 36), l_sz, (-14016707), true, 0, false);
while (((l_ph > (l_qh - 30)) && (l_sz > 11))) { (l_sz = l_sz - 1);
(l_ph = l_p.para(this.q, 0, 0, (l_w - 36), l_sz, (-14016707), true, 0, false)); }
(l_qh = kg_U.min(l_qh, kg_U.max(150, (l_ph + 50))));
dynamic l_yy = (l_y + kg_U.max(0, ((((l_h - l_ah) - 14) - l_qh) / 2)));
this.a.box(l_x, (l_yy + 6), l_w, l_qh, 20, 1140850688);
this.a.box(l_x, l_yy, l_w, l_qh, 20, (-1817));
this.a.edge(l_x, l_yy, l_w, l_qh, 20, (-868018), 2);
l_p.para(this.q, (l_x + 18), (l_yy + ((l_qh - l_ph) / 2)), (l_w - 36), l_sz, (-14016707), true, 0, true);
if ((this.left > 0)) { this.a.txt(hxAdd('⏱ ', HxMath.ceil(this.left)), (l_x + (l_w / 2)), (l_yy + 16), 14, ((this.left < 6) ? (-4179669) : (-7701858)), true, null, null); }
(l_yy = (l_yy + (l_qh + 14)));
{ dynamic l_g = 0;
dynamic l_g__1 = l_n;
while ((l_g < l_g__1)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_bw = ((l_wide == true) ? ((l_w - 10) / 2) : l_w);
dynamic l_bx = (l_x + ((l_wide == true) ? (hxMod(l_i, 2) * (l_bw + 10)) : 0));
dynamic l_by = (l_yy + (((l_wide == true) ? hxInt((l_i / 2)) : l_i) * (l_bh + 9)));
dynamic l_r = (hxGet(this.an, l_i) == this.right);
dynamic l_c; if ((this.got >= 0)) { { 
l_c = ((l_r == true) ? (-9715879) : ((l_i == this.got) ? (-1733769) : (-2567964))); } } else { l_c = (-922885); }
dynamic l_d = this.a.pressed(l_bx, l_by, l_bw, l_bh);
l_p.save();
if ((HxArr.indexOf(this.off, l_i, null) >= 0)) { l_p.alpha(0.25); }
this.a.box(l_bx, (l_by + 3), l_bw, l_bh, 14, 1073741824);
this.a.box(l_bx, (l_by + ((l_d == true) ? 2 : 0)), l_bw, l_bh, 14, l_c);
this.a.txt(hxGet(this.an, l_i), (l_bx + (l_bw / 2)), ((l_by + (l_bh / 2)) + ((l_d == true) ? 2 : 0)), 18, (((this.got >= 0) && (l_r == true)) ? (-1) : (-12901272)), true, 0, (l_bw - 20));
l_p.restore();
dynamic l_k = l_i;
if ((((this.got < 0) && !(this.lock == true)) && (HxArr.indexOf(this.off, l_i, null) < 0))) { this.a.spot(l_bx, l_by, l_bw, l_bh, () { l_gthis.choose(l_k); }); } } } }
  void nw_kg_Ask(dynamic l_a, dynamic l_q, dynamic l_an, dynamic l_secs, dynamic l_done) { (this.a = l_a);
(this.q = l_q);
(this.right = hxGet(l_an, 0));
(this.an = kg_U.shuffle(HxArr.slice(l_an, 0, 4)));
(this.left = l_secs);
(this.done = l_done); }
}
class kg_Dict {
  static dynamic L;
  static dynamic all(dynamic l_a) { if ((kg_Dict.L != null)) { return kg_Dict.L; }
dynamic l_o = <dynamic>[];
dynamic l_was = '';
{ dynamic l_g = 0;
dynamic l_g__1 = HxStr.split(l_a.p.data('words.txt'), '\n');
while ((l_g < l_g__1.length)) { dynamic l_s = hxGet(l_g__1, l_g);
(l_g = l_g + 1);
if ((l_s == '')) { continue; }
dynamic l_k = (HxStr.charCodeAt(l_s, 0) - 48);
(l_was = hxAdd(HxStr.substr(l_was, 0, l_k), HxStr.substr(l_s, 1, null)));
HxArr.push(l_o, l_was); } }
(kg_Dict.L = l_o);
return l_o; }
  static dynamic at(dynamic l_l, dynamic l_w) { dynamic l_x = 0;
dynamic l_y = l_l.length;
while ((l_x < l_y)) { dynamic l_m = ((l_x + l_y) >> 1);
if ((hxGet(l_l, l_m).compareTo(l_w) < 0)) { (l_x = (l_m + 1)); } else { (l_y = l_m); } }
return l_x; }
  static dynamic has(dynamic l_l, dynamic l_w) { dynamic l_i = kg_Dict.at(l_l, l_w);
if ((l_i < l_l.length)) { return (hxGet(l_l, l_i) == l_w); } else { return false; } }
}
class kg_SudokuMaker {
  static dynamic ALL = 1022;
  static dynamic UN = kg_SudokuMaker.units();
  static dynamic PEER = kg_SudokuMaker.peers();
  static dynamic boxOf(dynamic l_i) { return ((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3))); }
  static dynamic units() { dynamic l_u = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 9)) { dynamic l_k = hxPost(l_g, l_g = l_g + 1);
dynamic l_g__1 = <dynamic>[];
{ HxArr.push(l_g__1, (l_k * 9));
HxArr.push(l_g__1, ((l_k * 9) + 1));
HxArr.push(l_g__1, ((l_k * 9) + 2));
HxArr.push(l_g__1, ((l_k * 9) + 3));
HxArr.push(l_g__1, ((l_k * 9) + 4));
HxArr.push(l_g__1, ((l_k * 9) + 5));
HxArr.push(l_g__1, ((l_k * 9) + 6));
HxArr.push(l_g__1, ((l_k * 9) + 7));
HxArr.push(l_g__1, ((l_k * 9) + 8)); }
HxArr.push(l_u, l_g__1);
dynamic l_g__2 = <dynamic>[];
{ HxArr.push(l_g__2, l_k);
HxArr.push(l_g__2, (9 + l_k));
HxArr.push(l_g__2, (18 + l_k));
HxArr.push(l_g__2, (27 + l_k));
HxArr.push(l_g__2, (36 + l_k));
HxArr.push(l_g__2, (45 + l_k));
HxArr.push(l_g__2, (54 + l_k));
HxArr.push(l_g__2, (63 + l_k));
HxArr.push(l_g__2, (72 + l_k)); }
HxArr.push(l_u, l_g__2);
dynamic l_g__3 = <dynamic>[];
{ dynamic l_g__4 = 0;
while ((l_g__4 < 9)) { dynamic l_j = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
HxArr.push(l_g__3, (((((hxInt((l_k / 3)) * 3) + hxInt((l_j / 3))) * 9) + (hxMod(l_k, 3) * 3)) + hxMod(l_j, 3))); } }
HxArr.push(l_u, l_g__3); } }
return l_u; }
  static dynamic peers() { dynamic l_o = <dynamic>[];
{ dynamic l_g = 0;
while ((l_g < 81)) { dynamic l_i = hxPost(l_g, l_g = l_g + 1);
dynamic l_p = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 81)) { dynamic l_j = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
if (((l_j != l_i) && (((hxInt((l_i / 9)) == hxInt((l_j / 9))) || (hxMod(l_i, 9) == hxMod(l_j, 9))) || (((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3))) == ((hxInt((hxInt((l_j / 9)) / 3)) * 3) + hxInt((hxMod(l_j, 9) / 3))))))) { HxArr.push(l_p, l_j); } } }
HxArr.push(l_o, l_p); } }
return l_o; }
  static dynamic BITS = (() { { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 1024)) { dynamic l_x = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
dynamic l_c = 0;
dynamic l_v = l_x;
while ((l_v > 0)) { (l_v = (l_v & (l_v - 1)));
(l_c = l_c + 1); }
HxArr.push(l_g, l_c); } }
return l_g; } })();
  static dynamic count(dynamic l_g, dynamic l_limit) { dynamic l_a = HxArr.copy(l_g);
dynamic l_g__1 = <dynamic>[];
{ HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0);
HxArr.push(l_g__1, 0); }
dynamic l_R = l_g__1;
dynamic l_C = HxArr.copy(l_R);
dynamic l_B = HxArr.copy(l_R);
dynamic l_n = <dynamic>[0];
{ dynamic l_g__2 = 0;
while ((l_g__2 < 81)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
if ((hxGet(l_a, l_i) != 0)) { { dynamic l_b = hxShl(1, hxGet(l_a, l_i));
dynamic l_index = hxInt((l_i / 9));
(hxSet(l_R, l_index, (hxGet(l_R, l_index) | l_b)));
(() { final t_9 = l_C; final u_t_9 = hxMod(l_i, 9); final o_t_9 = hxGet(t_9, u_t_9); final n_t_9 = (o_t_9 | l_b); hxSet(t_9, u_t_9, n_t_9); return n_t_9; })();
dynamic l_index__1 = ((hxInt((hxInt((l_i / 9)) / 3)) * 3) + hxInt((hxMod(l_i, 9) / 3)));
(hxSet(l_B, l_index__1, (hxGet(l_B, l_index__1) | l_b))); } } } }
dynamic l_rec = <dynamic>[null];
(hxSet(l_rec, 0, () { dynamic l_best = (-1);
dynamic l_bm = 0;
dynamic l_bc = 10;
{ dynamic l_g__3 = 0;
while ((l_g__3 < 81)) { dynamic l_i__1 = hxPost(l_g__3, l_g__3 = l_g__3 + 1);
if ((hxGet(l_a, l_i__1) == 0)) { { dynamic l_m = (1022 & (~((hxGet(l_R, hxInt((l_i__1 / 9))) | hxGet(l_C, hxMod(l_i__1, 9))) | hxGet(l_B, ((hxInt((hxInt((l_i__1 / 9)) / 3)) * 3) + hxInt((hxMod(l_i__1, 9) / 3)))))));
dynamic l_c = hxGet(kg_SudokuMaker.BITS, l_m);
if ((l_c < l_bc)) { { (l_bc = l_c);
(l_best = l_i__1);
(l_bm = l_m);
if ((l_c < 2)) { break; } } } } } } }
if ((l_best < 0)) { { hxPost(hxGet(l_n, 0), hxSet(l_n, 0, hxGet(l_n, 0) + 1));
return (hxGet(l_n, 0) >= l_limit); } }
if ((l_bm == 0)) { return false; }
dynamic l_r = hxInt((l_best / 9));
dynamic l_c__1 = hxMod(l_best, 9);
dynamic l_x = ((hxInt((hxInt((l_best / 9)) / 3)) * 3) + hxInt((hxMod(l_best, 9) / 3)));
{ dynamic l_g__4 = 1;
while ((l_g__4 < 10)) { dynamic l_d = hxPost(l_g__4, l_g__4 = l_g__4 + 1);
dynamic l_b__1 = hxShl(1, l_d);
if (((l_bm & l_b__1) == 0)) { continue; }
(hxSet(l_a, l_best, l_d));
(hxSet(l_R, l_r, (hxGet(l_R, l_r) | l_b__1)));
(hxSet(l_C, l_c__1, (hxGet(l_C, l_c__1) | l_b__1)));
(hxSet(l_B, l_x, (hxGet(l_B, l_x) | l_b__1)));
if ((hxGet(l_rec, 0)() == true)) { return true; }
(hxSet(l_R, l_r, (hxGet(l_R, l_r) & (~l_b__1))));
(hxSet(l_C, l_c__1, (hxGet(l_C, l_c__1) & (~l_b__1))));
(hxSet(l_B, l_x, (hxGet(l_B, l_x) & (~l_b__1))));
(hxSet(l_a, l_best, 0)); } }
return false; }));
hxGet(l_rec, 0)();
return hxGet(l_n, 0); }
  static dynamic full() { dynamic l_g = <dynamic>[];
{ dynamic l_g__1 = 0;
while ((l_g__1 < 81)) { dynamic l_i = hxPost(l_g__1, l_g__1 = l_g__1 + 1);
HxArr.push(l_g, 0); } }
dynamic l_a = l_g;
dynamic l_g__2 = <dynamic>[];
{ HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 0); }
dynamic l_R = l_g__2;
dynamic l_C = HxArr.copy(l_R);
dynamic l_B = HxArr.copy(l_R);
dynamic l_rec = <dynamic>[null];
(hxSet(l_rec, 0, (dynamic l_i__1) { if ((l_i__1 == 81)) { return true; }
dynamic l_r = hxInt((l_i__1 / 9));
dynamic l_c = hxMod(l_i__1, 9);
dynamic l_x = ((hxInt((hxInt((l_i__1 / 9)) / 3)) * 3) + hxInt((hxMod(l_i__1, 9) / 3)));
dynamic l_m = (1022 & (~((hxGet(l_R, l_r) | hxGet(l_C, l_c)) | hxGet(l_B, l_x))));
{ dynamic l_g__3 = 0;
dynamic l_g__4 = kg_U.shuffle(<dynamic>[1, 2, 3, 4, 5, 6, 7, 8, 9]);
while ((l_g__3 < l_g__4.length)) { dynamic l_d = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
dynamic l_b = hxShl(1, l_d);
if (((l_m & l_b) == 0)) { continue; }
(hxSet(l_a, l_i__1, l_d));
(hxSet(l_R, l_r, (hxGet(l_R, l_r) | l_b)));
(hxSet(l_C, l_c, (hxGet(l_C, l_c) | l_b)));
(hxSet(l_B, l_x, (hxGet(l_B, l_x) | l_b)));
if ((hxGet(l_rec, 0)((l_i__1 + 1)) == true)) { return true; }
(hxSet(l_R, l_r, (hxGet(l_R, l_r) & (~l_b))));
(hxSet(l_C, l_c, (hxGet(l_C, l_c) & (~l_b))));
(hxSet(l_B, l_x, (hxGet(l_B, l_x) & (~l_b))));
(hxSet(l_a, l_i__1, 0)); } }
return false; }));
hxGet(l_rec, 0)(0);
return l_a; }
  static dynamic rate(dynamic l_g) { dynamic l_a = HxArr.copy(l_g);
dynamic l_g__1 = <dynamic>[];
{ dynamic l_g__2 = 0;
while ((l_g__2 < 81)) { dynamic l_i = hxPost(l_g__2, l_g__2 = l_g__2 + 1);
HxArr.push(l_g__1, ((hxGet(l_a, l_i) != 0) ? 0 : 1022)); } }
dynamic l_k = l_g__1;
dynamic l_lv = 1;
dynamic l_put; l_put = (dynamic l_i__1, dynamic l_d) { (hxSet(l_a, l_i__1, l_d));
(hxSet(l_k, l_i__1, 0));
{ dynamic l_g__3 = 0;
dynamic l_g__4 = hxGet(kg_SudokuMaker.PEER, l_i__1);
while ((l_g__3 < l_g__4.length)) { dynamic l_p = hxGet(l_g__4, l_g__3);
(l_g__3 = l_g__3 + 1);
(hxSet(l_k, l_p, (hxGet(l_k, l_p) & (~hxShl(1, l_d))))); } } };
{ dynamic l_g__5 = 0;
while ((l_g__5 < 81)) { dynamic l_i__2 = hxPost(l_g__5, l_g__5 = l_g__5 + 1);
if ((hxGet(l_a, l_i__2) != 0)) { { dynamic l_g__6 = 0;
dynamic l_g__7 = hxGet(kg_SudokuMaker.PEER, l_i__2);
while ((l_g__6 < l_g__7.length)) { dynamic l_p__1 = hxGet(l_g__7, l_g__6);
(l_g__6 = l_g__6 + 1);
(hxSet(l_k, l_p__1, (hxGet(l_k, l_p__1) & (~hxShl(1, hxGet(l_a, l_i__2)))))); } } } } }
while (true) { if ((HxArr.indexOf(l_a, 0, null) < 0)) { return l_lv; }
dynamic l_go = false;
{ dynamic l_g__8 = 0;
while ((l_g__8 < 81)) { dynamic l_i__3 = hxPost(l_g__8, l_g__8 = l_g__8 + 1);
if (((hxGet(l_a, l_i__3) == 0) && (hxGet(kg_SudokuMaker.BITS, hxGet(l_k, l_i__3)) == 1))) { { dynamic l_d__1 = 1;
while ((hxGet(l_k, l_i__3) != hxShl(1, l_d__1))) { (l_d__1 = l_d__1 + 1); }
l_put(l_i__3, l_d__1);
(l_go = true);
break; } } } }
if ((l_go == true)) { continue; }
{ dynamic l_g__9 = 0;
dynamic l_g__10 = kg_SudokuMaker.UN;
while ((l_g__9 < l_g__10.length)) { dynamic l_u = hxGet(l_g__10, l_g__9);
(l_g__9 = l_g__9 + 1);
{ dynamic l_g__11 = 1;
while ((l_g__11 < 10)) { dynamic l_d__2 = hxPost(l_g__11, l_g__11 = l_g__11 + 1);
dynamic l_at = (-1);
dynamic l_n = 0;
{ dynamic l_g__12 = 0;
while ((l_g__12 < l_u.length)) { dynamic l_i__4 = hxGet(l_u, l_g__12);
(l_g__12 = l_g__12 + 1);
if (((hxGet(l_k, l_i__4) & hxShl(1, l_d__2)) != 0)) { { (l_n = l_n + 1);
(l_at = l_i__4); } } } }
if ((l_n == 1)) { { l_put(l_at, l_d__2);
(l_go = true);
break; } } } }
if ((l_go == true)) { break; } } }
if ((l_go == true)) { { if ((l_lv < 2)) { (l_lv = 2); }
continue; } }
{ dynamic l_g__13 = 0;
dynamic l_g__14 = kg_SudokuMaker.UN;
while ((l_g__13 < l_g__14.length)) { dynamic l_u__1 = hxGet(l_g__14, l_g__13);
(l_g__13 = l_g__13 + 1);
{ dynamic l_g__15 = 0;
while ((l_g__15 < l_u__1.length)) { dynamic l_x = hxGet(l_u__1, l_g__15);
(l_g__15 = l_g__15 + 1);
if (((hxGet(l_a, l_x) == 0) && (hxGet(kg_SudokuMaker.BITS, hxGet(l_k, l_x)) == 2))) { { dynamic l_g__16 = 0;
while ((l_g__16 < l_u__1.length)) { dynamic l_y = hxGet(l_u__1, l_g__16);
(l_g__16 = l_g__16 + 1);
if (((l_y > l_x) && (hxGet(l_k, l_y) == hxGet(l_k, l_x)))) { { dynamic l_g__17 = 0;
while ((l_g__17 < l_u__1.length)) { dynamic l_z = hxGet(l_u__1, l_g__17);
(l_g__17 = l_g__17 + 1);
if ((((l_z != l_x) && (l_z != l_y)) && ((hxGet(l_k, l_z) & hxGet(l_k, l_x)) != 0))) { { (hxSet(l_k, l_z, (hxGet(l_k, l_z) & (~hxGet(l_k, l_x)))));
(l_go = true); } } } } } } } } } }
{ dynamic l_g__18 = 1;
while ((l_g__18 < 10)) { dynamic l_d__3 = hxPost(l_g__18, l_g__18 = l_g__18 + 1);
dynamic l_b = hxShl(1, l_d__3);
dynamic l_g__19 = <dynamic>[];
{ dynamic l_g__20 = 0;
while ((l_g__20 < l_u__1.length)) { dynamic l_i__5 = hxGet(l_u__1, l_g__20);
(l_g__20 = l_g__20 + 1);
if (((hxGet(l_k, l_i__5) & l_b) != 0)) { HxArr.push(l_g__19, l_i__5); } } }
dynamic l_s = l_g__19;
if (((l_s.length < 2) || (l_s.length > 3))) { continue; }
{ dynamic l_g__21 = 0;
dynamic l_g__22 = kg_SudokuMaker.UN;
while ((l_g__21 < l_g__22.length)) { dynamic l_v = hxGet(l_g__22, l_g__21);
(l_g__21 = l_g__21 + 1);
if ((l_v != l_u__1)) { { dynamic l_all = true;
{ dynamic l_g__23 = 0;
while ((l_g__23 < l_s.length)) { dynamic l_i__6 = hxGet(l_s, l_g__23);
(l_g__23 = l_g__23 + 1);
if ((HxArr.indexOf(l_v, l_i__6, null) < 0)) { (l_all = false); } } }
if ((l_all == true)) { { dynamic l_g__24 = 0;
while ((l_g__24 < l_v.length)) { dynamic l_i__7 = hxGet(l_v, l_g__24);
(l_g__24 = l_g__24 + 1);
if (((HxArr.indexOf(l_u__1, l_i__7, null) < 0) && ((hxGet(l_k, l_i__7) & l_b) != 0))) { { (hxSet(l_k, l_i__7, (hxGet(l_k, l_i__7) & (~l_b))));
(l_go = true); } } } } } } } } } } } } }
if (!(l_go == true)) { return 4; }
(l_lv = 3); } }
  static dynamic make(dynamic l_level) { dynamic l_end = (HxSys.time() + 9);
dynamic l_best = null;
dynamic l_bd = 99;
dynamic l_want = ((l_level == 'hard') ? 3 : ((l_level == 'ultra') ? 4 : 0));
dynamic l_clues = ((l_level == 'easy') ? 40 : ((l_level == 'medium') ? 32 : 0));
while (true) { dynamic l_sol = kg_SudokuMaker.full();
dynamic l_g = HxArr.copy(l_sol);
dynamic l_n = 81;
{ dynamic l_g__1 = 0;
dynamic l_g__2 = <dynamic>[];
{ HxArr.push(l_g__2, 0);
HxArr.push(l_g__2, 1);
HxArr.push(l_g__2, 2);
HxArr.push(l_g__2, 3);
HxArr.push(l_g__2, 4);
HxArr.push(l_g__2, 5);
HxArr.push(l_g__2, 6);
HxArr.push(l_g__2, 7);
HxArr.push(l_g__2, 8);
HxArr.push(l_g__2, 9);
HxArr.push(l_g__2, 10);
HxArr.push(l_g__2, 11);
HxArr.push(l_g__2, 12);
HxArr.push(l_g__2, 13);
HxArr.push(l_g__2, 14);
HxArr.push(l_g__2, 15);
HxArr.push(l_g__2, 16);
HxArr.push(l_g__2, 17);
HxArr.push(l_g__2, 18);
HxArr.push(l_g__2, 19);
HxArr.push(l_g__2, 20);
HxArr.push(l_g__2, 21);
HxArr.push(l_g__2, 22);
HxArr.push(l_g__2, 23);
HxArr.push(l_g__2, 24);
HxArr.push(l_g__2, 25);
HxArr.push(l_g__2, 26);
HxArr.push(l_g__2, 27);
HxArr.push(l_g__2, 28);
HxArr.push(l_g__2, 29);
HxArr.push(l_g__2, 30);
HxArr.push(l_g__2, 31);
HxArr.push(l_g__2, 32);
HxArr.push(l_g__2, 33);
HxArr.push(l_g__2, 34);
HxArr.push(l_g__2, 35);
HxArr.push(l_g__2, 36);
HxArr.push(l_g__2, 37);
HxArr.push(l_g__2, 38);
HxArr.push(l_g__2, 39);
HxArr.push(l_g__2, 40); }
dynamic l_g__3 = kg_U.shuffle(l_g__2);
while ((l_g__1 < l_g__3.length)) { dynamic l_i = hxGet(l_g__3, l_g__1);
(l_g__1 = l_g__1 + 1);
dynamic l_j = (80 - l_i);
if (((l_clues > 0) && (l_n <= l_clues))) { break; }
dynamic l_a = hxGet(l_g, l_i);
dynamic l_b = hxGet(l_g, l_j);
(hxSet(l_g, l_i, 0));
(hxSet(l_g, l_j, 0));
if ((kg_SudokuMaker.count(l_g, 2) != 1)) { { (hxSet(l_g, l_i, l_a));
(hxSet(l_g, l_j, l_b)); } } else { (l_n = (l_n - ((l_i == l_j) ? 1 : 2))); } } }
dynamic l_r = kg_SudokuMaker.rate(l_g);
dynamic l_d; if ((l_want > 0)) { { 
l_d = ((l_r > l_want) ? (l_r - l_want) : (l_want - l_r)); } } else { l_d = ((l_r <= 2) ? 0 : 1); }
if ((l_d < l_bd)) { { (l_bd = l_d);
(l_best = <String, dynamic>{'grid': l_g, 'sol': l_sol}); } }
if (((l_d == 0) || (HxSys.time() > l_end))) { return l_best; } } }
}
class kg_Plane {
  dynamic kind = 1;
  dynamic look = 0;
  dynamic col = 0;
  dynamic x = 0.0;
  dynamic y = 0.0;
  dynamic course = 0.0;
  dynamic nose = 0.0;
  dynamic state = 'air';
  dynamic way = <dynamic>[];
  dynamic to = null;
  dynamic at = null;
  dynamic fromB = false;
  dynamic high = 1.0;
  dynamic along = 0.0;
  dynamic shown = 1.0;
  dynamic age = 0.0;
  dynamic bank = 0.0;
  dynamic trail = <dynamic>[];
  dynamic tr = 0.0;
  dynamic wait = 0.0;
  dynamic medic = 0.0;
  dynamic full = 46.0;
  dynamic inside = false;
  dynamic warn = false;
  dynamic hold = null;
  dynamic v = 0.0;
  dynamic id = 0;
  void nw_kg_Plane() {  }
}
class kg_Wrote implements kg_Answer {
  dynamic f;
  dynamic got(dynamic l_ok, dynamic l_s) { if ((l_ok == 1)) { this.f(((l_s == null) ? '' : l_s)); } }
  void nw_kg_Wrote(dynamic l_f) { (this.f = l_f); }
}
