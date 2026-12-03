"""Shared pieces for the NGW-06..17 boards (spec 009). Writes .dc.html files in the
same format as the approved NGW-01..05 boards."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'docs', 'design', 'fontes', 'claude-design-v2'))
BASE_CSS = open(os.path.join(HERE, 'base.css')).read()

ACC = '#5E7A64'  # Studio Bela Flor accent (demo salon of NGW-01..05)

EXTRA_CSS = r"""
/* salão: serviços, equipe e horários (NGW-06 a NGW-17, spec 009) */
.side{position:absolute;left:0;top:56px;bottom:0;width:240px;padding:16px 16px 16px 16px;border-right:1px solid #EBDDDC;background:#F8F5F2;display:flex;flex-direction:column;gap:2px}
.side .ovl{padding:8px 12px 8px}
.si{height:48px;display:flex;align-items:center;gap:12px;padding:0 12px;border-radius:12px;font-size:14px;line-height:20px;font-weight:500;color:#45243A;position:relative;white-space:nowrap}
.si svg{width:20px;height:20px;color:#6B3B52}
.si.on{background:#FFFDFB;font-weight:600;color:#6B3B52;box-shadow:0 8px 24px rgba(107,59,82,.08)}
.si.on::before{content:"";position:absolute;left:0;top:12px;bottom:12px;width:3px;border-radius:0 3px 3px 0;background:#B63B64}
.si .cnt{margin-left:auto}
.main{position:absolute;left:240px;right:0;top:56px;bottom:0;overflow:hidden;display:flex;flex-direction:column}
.ph-h{height:76px;flex:none;display:flex;align-items:center;gap:12px;padding:0 24px}
.ph-b{flex:1;min-height:0;overflow:hidden;padding:0 24px}
.banner{display:flex;align-items:center;gap:12px;padding:12px 24px;font-size:14px;line-height:20px;flex:none}
.banner svg{width:20px;height:20px;flex:none}
.bn-warn{background:#FBF0DC;color:#45243A}.bn-warn svg,.bn-warn strong{color:#8A5A0B}
.bn-mute{background:#EBDDDC;color:#45243A}.bn-mute svg,.bn-mute strong{color:#6B3B52}
.bn-info{background:#FAD8E2;color:#45243A}.bn-info svg,.bn-info strong{color:#6B3B52}
.ro{display:inline-flex;align-items:center;gap:6px;height:28px;border-radius:14px;padding:0 12px;font-size:12px;line-height:16px;font-weight:600;background:#EBDDDC;color:#6B3B52;white-space:nowrap;flex:none}
.ro svg{width:14px;height:14px}
.cat{display:flex;align-items:center;gap:10px;height:44px;margin-top:20px}
.cat:first-child{margin-top:0}
.cat i{display:block;width:14px;height:3px;border-radius:2px;flex:none}
.cat .hl{font-size:16px;line-height:22px}
.th{width:48px;height:48px;border-radius:12px;object-fit:cover;display:block;flex:none;background:#EBDDDC}
.th.ni{display:flex;align-items:center;justify-content:center;color:#6B3B52;background:#FAD8E2}
.th.ni svg{width:22px;height:22px}
.meta{font-size:12px;line-height:16px;color:#7A5A67;margin-top:2px}
.tags{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px}
.drag{width:48px;height:48px;display:flex;align-items:center;justify-content:center;color:#7A5A67;flex:none}
.drag svg{width:20px;height:20px}
.mv{width:48px;height:48px;border-radius:50%;display:flex;align-items:center;justify-content:center;color:#6B3B52;background:#FFFDFB;border:1px solid #EBDDDC;flex:none}
.mv svg{width:20px;height:20px}
.mv.off{color:#C9A7A3}
.lift{box-shadow:0 12px 28px rgba(107,59,82,.18)!important;position:relative;z-index:2}
.menu{position:absolute;background:#FFFDFB;border-radius:16px;box-shadow:0 12px 28px rgba(69,36,58,.2);padding:8px 0;z-index:4;min-width:220px}
.mi{height:48px;display:flex;align-items:center;gap:12px;padding:0 16px;font-size:14px;line-height:20px;color:#45243A;white-space:nowrap}
.mi svg{width:20px;height:20px;color:#6B3B52}
.mi.dn,.mi.dn svg{color:#A3262E}
.mi+.sepl{height:1px;background:#EBDDDC;margin:4px 0}
.sepl{height:1px;background:#EBDDDC;margin:4px 0}
.sec{background:#FFFDFB;border-radius:20px;box-shadow:0 8px 24px rgba(107,59,82,.08);padding:20px 24px}
.sec>h2{margin:0}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:16px}
.grid3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px}
.sel{height:52px;border-radius:14px;background:#FFFDFB;border:1px solid #C9A7A3;display:flex;align-items:center;gap:10px;padding:0 14px 0 16px;font-size:16px;line-height:24px;color:#45243A}
.sel svg{width:20px;height:20px;color:#6B3B52}
.sel .grow{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.unit{font-size:14px;line-height:20px;color:#7A5A67;white-space:nowrap}
.err-t{display:flex;align-items:flex-start;gap:6px;font-size:12px;line-height:16px;color:#A3262E}
.err-t svg{width:14px;height:14px;margin-top:1px;flex:none}
.chk{width:22px;height:22px;border-radius:6px;border:1.5px solid #C9A7A3;display:flex;align-items:center;justify-content:center;flex:none;background:#FFFDFB}
.chk.on{background:#B63B64;border-color:#B63B64;color:#FFFFFF}
.chk.on svg{width:16px;height:16px}
.sw{width:44px;height:26px;border-radius:13px;background:#C9A7A3;position:relative;flex:none}
.sw::after{content:"";position:absolute;left:3px;top:3px;width:20px;height:20px;border-radius:50%;background:#FFFFFF;box-shadow:0 1px 3px rgba(69,36,58,.2)}
.sw.on{background:#B63B64}
.sw.on::after{left:21px}
.chip{height:40px;border-radius:20px;border:1px solid #EBDDDC;background:#FFFDFB;display:inline-flex;align-items:center;gap:8px;padding:0 16px;font-size:14px;line-height:20px;font-weight:600;color:#6B3B52;white-space:nowrap;flex:none}
.chip svg{width:16px;height:16px}
.chip.on{background:#B63B64;border-color:#B63B64;color:#FFFFFF;box-shadow:0 8px 20px rgba(182,59,100,.24)}
.chip.lock{background:#FAD8E2;border-color:#FAD8E2;color:#6B3B52;box-shadow:none}
.time{height:44px;border-radius:12px;background:#FFFDFB;border:1px solid #C9A7A3;display:flex;align-items:center;gap:8px;padding:0 12px;font-size:16px;line-height:24px;color:#45243A;width:104px;flex:none}
.time svg{width:18px;height:18px;color:#6B3B52}
.time.bad{border:1.5px solid #A3262E}
.time.chg{border:1.5px solid #B63B64}
.dayrow{display:flex;align-items:flex-start;gap:16px;min-height:56px;padding:6px 20px}
.dayrow+.dayrow{border-top:1px solid #EBDDDC}
.dayrow .dn{width:92px;flex:none;height:44px;display:flex;align-items:center;font-size:16px;line-height:22px;font-weight:600;color:#45243A}
.ap{display:flex;align-items:center;gap:12px;min-height:56px;padding:8px 0}
.ap+.ap{border-top:1px solid #EBDDDC}
.ap .when{width:104px;flex:none}
.dlg{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);background:#FFFDFB;border-radius:28px;box-shadow:0 24px 64px rgba(69,36,58,.28);z-index:6;display:flex;flex-direction:column}
.dlgc{background:#FFFDFB;border-radius:28px;box-shadow:0 12px 40px rgba(69,36,58,.16);display:flex;flex-direction:column}
.dh{display:flex;align-items:flex-start;gap:12px;padding:24px 24px 0}
.dh .pf{flex:1}
.db{padding:16px 24px 0}
.df{padding:20px 24px 24px;display:flex;flex-direction:column;align-items:stretch;gap:4px}
.df .btn.txt{height:48px}
.num{display:flex;align-items:center;gap:12px}
.num b{font-family:'Playfair Display',Georgia,serif;font-weight:600;font-size:22px;line-height:28px;color:#6B3B52;font-variant-numeric:lining-nums;min-width:28px}
.blk{border-radius:16px;border:1px solid #EBDDDC;padding:14px 16px}
.blk+.blk{margin-top:12px}
.bh{display:flex;align-items:center;gap:10px}
.bh svg{width:20px;height:20px;flex:none}
.sheetlbl{font-size:12px;line-height:16px;font-weight:600;letter-spacing:.6px;text-transform:uppercase;color:#7A5A67;margin:0 0 8px}
.board{padding:24px 24px;display:grid;gap:20px 24px;align-content:start}
.ptile{position:relative;border-radius:16px;overflow:hidden;background:#EBDDDC}
.ptile img{width:100%;height:100%;object-fit:cover;display:block}
.ptile .cap2{position:absolute;left:0;right:0;bottom:0;padding:8px 10px;background:linear-gradient(0deg,rgba(69,36,58,.72),rgba(69,36,58,0));color:#FFFFFF;font-size:12px;line-height:16px;font-weight:600}
.ptile.down img{filter:grayscale(1) opacity(.45)}
.addt{border-radius:16px;border:1.5px dashed #C9A7A3;background:#FFFDFB;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;color:#B63B64;font-size:14px;line-height:20px;font-weight:600}
.addt svg{width:28px;height:28px}
.prog{height:6px;border-radius:3px;background:#EBDDDC;position:relative;overflow:hidden}
.prog>i{position:absolute;left:0;top:0;bottom:0;border-radius:3px;background:#B63B64;display:block}
.sw-c{width:36px;height:36px;border-radius:50%;flex:none;display:block}
.sw-c.on{box-shadow:0 0 0 2px #FFFDFB,0 0 0 4px #B63B64}
.cover{position:relative;height:176px;border-radius:20px 20px 0 0;overflow:hidden}
.cover img{width:100%;height:100%;object-fit:cover;display:block}
.cover .shade{position:absolute;inset:0;background:linear-gradient(180deg,rgba(69,36,58,0) 30%,rgba(69,36,58,.66) 100%)}
.fil{height:4px;border-radius:2px}
.dim2{position:absolute;inset:0;background:rgba(69,36,58,.46);z-index:5}
.pane{position:absolute;right:0;top:56px;bottom:0;width:408px;background:#FFFDFB;border-left:1px solid #EBDDDC;box-shadow:-12px 0 32px rgba(69,36,58,.08);display:flex;flex-direction:column;z-index:3}
.pane-h{height:64px;flex:none;display:flex;align-items:center;gap:8px;padding:0 12px 0 24px;border-bottom:1px solid #EBDDDC}
.pane-b{flex:1;min-height:0;overflow:hidden;padding:20px 24px}
.pane-f{flex:none;padding:16px 24px 20px;border-top:1px solid #EBDDDC;display:flex;flex-direction:column;gap:4px}
.actbar{flex:none;display:flex;align-items:center;gap:12px;padding:12px 24px;background:#FFFDFB;border-top:1px solid #EBDDDC;box-shadow:0 -8px 24px rgba(107,59,82,.06)}
.n-ok{background:#E4F0E8;color:#45243A}.n-ok svg,.n-ok strong{color:#2F6B4F}
.tags .tag{white-space:normal;height:auto;min-height:24px;padding-top:4px;padding-bottom:4px}
.pbar{flex:none;padding:12px 20px 34px;background:#FFFDFB;box-shadow:0 -8px 24px rgba(107,59,82,.06);display:flex;flex-direction:column;gap:8px}
"""

ICONS = {
    'close': '<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
    'chev-r': '<path d="m9 6 6 6-6 6"/>',
    'chev-d': '<path d="m6 9 6 6 6-6"/>',
    'chev-u': '<path d="m6 15 6-6 6 6"/>',
    'chev-l': '<path d="m15 6-6 6 6 6"/>',
    'back': '<path d="M19.5 12h-15M10.5 6l-6 6 6 6"/>',
    'check': '<path d="m5.5 12.5 4.5 4.5 8.5-9.5"/>',
    'check-c': '<circle cx="12" cy="12" r="8.5"/><path d="m8 12.3 2.7 2.7L16 9.5"/>',
    'info': '<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>',
    'alert': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5v5.5M12 16.3h.01"/>',
    'warn': '<path d="M12 4.5 20.5 19h-17z"/><path d="M12 10v4.5M12 16.8h.01"/>',
    'clock': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    'cal': '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 9.5h16M8 3v4M16 3v4"/>',
    'cal-x': '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 9.5h16M8 3v4M16 3v4M10 13l4 4M14 13l-4 4"/>',
    'cal-p': '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 9.5h16M8 3v4M16 3v4M12 12.5v4M10 14.5h4"/>',
    'user': '<circle cx="12" cy="8.5" r="3.8"/><path d="M4.5 20c1.3-3.3 4.1-5 7.5-5s6.2 1.7 7.5 5"/>',
    'user-x': '<circle cx="12" cy="8.5" r="3.8"/><path d="M4.5 20c1.3-3.3 4.1-5 7.5-5s6.2 1.7 7.5 5M4 4l16 16"/>',
    'users': '<circle cx="9" cy="9" r="3.3"/><path d="M3 19c1-2.8 3.3-4.3 6-4.3s5 1.5 6 4.3"/><circle cx="16.5" cy="8" r="2.6"/><path d="M15.5 13.2c2.4-.3 4.5 1 5.5 3.6"/>',
    'scissors': '<circle cx="6.5" cy="7" r="2.5"/><circle cx="6.5" cy="17" r="2.5"/><path d="M8.6 8.4 19.5 17M8.6 15.6 19.5 7"/>',
    'list': '<path d="M9 7h11M9 12h11M9 17h11M4.5 7h.01M4.5 12h.01M4.5 17h.01"/>',
    'sliders': '<path d="M4 7.5h9M17.5 7.5H20M4 16.5h2.5M11 16.5h9"/><circle cx="15.2" cy="7.5" r="2.2"/><circle cx="8.8" cy="16.5" r="2.2"/>',
    'palette': '<path d="M12 3.5a8.5 8.5 0 0 0 0 17c1.2 0 1.8-.8 1.8-1.7 0-1.3-1-1.6-1-2.8 0-1 .8-1.7 1.8-1.7h2.2a3.7 3.7 0 0 0 3.7-3.7c0-4-3.8-7.1-8.5-7.1z"/><circle cx="7.8" cy="11" r="1"/><circle cx="10" cy="7.3" r="1"/><circle cx="14.5" cy="7.5" r="1"/>',
    'image': '<rect x="3.5" y="5" width="17" height="14" rx="2.5"/><circle cx="9" cy="10" r="1.8"/><path d="m4 17.5 5-4.5 4 3.5 3-2.5 4 3.5"/>',
    'camera': '<rect x="3.5" y="6" width="17" height="13" rx="2.5"/><circle cx="12" cy="12.5" r="3.2"/><path d="M8.5 6 10 4h4l1.5 2"/>',
    'upload': '<path d="M12 15V4.5M12 4.5l-4 4M12 4.5l4 4"/><path d="M5 12.5V18a1.5 1.5 0 0 0 1.5 1.5h11A1.5 1.5 0 0 0 19 18v-5.5"/>',
    'plus': '<path d="M12 6v12M6 12h12"/>',
    'minus': '<path d="M6 12h12"/>',
    'dots': '<circle cx="6" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="18" cy="12" r="1.2"/>',
    'drag': '<circle cx="9" cy="7" r="1"/><circle cx="15" cy="7" r="1"/><circle cx="9" cy="12" r="1"/><circle cx="15" cy="12" r="1"/><circle cx="9" cy="17" r="1"/><circle cx="15" cy="17" r="1"/>',
    'arrow-u': '<path d="M12 19V5M6 11l6-6 6 6"/>',
    'arrow-d': '<path d="M12 5v14M6 13l6 6 6-6"/>',
    'pause': '<circle cx="12" cy="12" r="8.5"/><path d="M10 9v6M14 9v6"/>',
    'play': '<circle cx="12" cy="12" r="8.5"/><path d="m10 8.8 5 3.2-5 3.2z"/>',
    'edit': '<path d="M15 5.5l3.5 3.5L9 18.5H5.5V15z"/><path d="M13 7.5l3.5 3.5"/>',
    'trash': '<path d="M4.5 7h15M9.5 7V4.5h5V7M6.5 7l1 13h9l1-13"/>',
    'lock': '<rect x="5.5" y="10.5" width="13" height="9" rx="2"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
    'eye': '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
    'eye-off': '<path d="M3.5 3.5l17 17"/><path d="M10 6c.6-.1 1.3-.2 2-.2 6 0 9.5 6.5 9.5 6.5a17 17 0 0 1-2.6 3.4M6.6 7.3A17 17 0 0 0 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.3-1"/>',
    'flag': '<path d="M5.5 20.5V4.5"/><path d="M5.5 4.5h11.5l-2.3 4 2.3 4H5.5"/>',
    'wifi-off': '<path d="M3.5 9a12.5 12.5 0 0 1 17 0M6.5 12.2a8 8 0 0 1 11 0M9.5 15.4a3.6 3.6 0 0 1 5 0M12 19h.01M4 4l16 16"/>',
    'retry': '<path d="M19 12.5a7 7 0 1 1-2-5.4"/><path d="M19.5 4.5V9H15"/>',
    'chat': '<path d="M4.5 19.5V7a2 2 0 0 1 2-2h11a2 2 0 0 1 2 2v7.5a2 2 0 0 1-2 2H8z"/>',
    'ext': '<path d="M7 17 17 7M9 7h8v8"/>',
    'store': '<path d="M4 9.5 5.5 4.5h13L20 9.5"/><path d="M4 9.5a2.7 2.7 0 0 0 5.3 0 2.7 2.7 0 0 0 5.4 0 2.7 2.7 0 0 0 5.3 0"/><path d="M5.5 12v7.5h13V12M10 19.5v-4h4v4"/>',
    'sparkle': '<path d="M12 4l1.6 4.8L18.5 10.5l-4.9 1.7L12 17l-1.6-4.8L5.5 10.5l4.9-1.7z"/>',
    'hourglass': '<path d="M7 4h10M7 20h10M8 4v3.5l4 4.5 4-4.5V4M8 20v-3.5l4-4.5 4 4.5V20"/>',
    'shield': '<path d="M12 3.5 5 6v5.5c0 4.2 2.9 7.4 7 9 4.1-1.6 7-4.8 7-9V6z"/><path d="m9 12 2.2 2.2L15 10.5"/>',
    'star': '<path d="M12 3.6l2.5 5.2 5.7.8-4.1 4 1 5.7-5.1-2.7-5.1 2.7 1-5.7-4.1-4 5.7-.8z"/>',
    'calendar-days': '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 9.5h16M8 3v4M16 3v4M8 13h.01M12 13h.01M16 13h.01M8 16.5h.01M12 16.5h.01"/>',
    'sun': '<circle cx="12" cy="12" r="3.8"/><path d="M12 3.5v2M12 18.5v2M3.5 12h2M18.5 12h2M6 6l1.4 1.4M16.6 16.6 18 18M6 18l1.4-1.4M16.6 7.4 18 6"/>',
    'plane': '<path d="M10.5 13.5 4 11l1.5-1.5 7 1 4-4a1.8 1.8 0 0 1 2.5 2.5l-4 4 1 7L14.5 21.5l-2.5-6.5-3 3v2l-1.2 1.2-1-3-3-1L5 16h2z"/>',
    'ban': '<circle cx="12" cy="12" r="8.5"/><path d="M6 6l12 12"/>',
    'question': '<circle cx="12" cy="12" r="8.5"/><path d="M9.7 9.5a2.4 2.4 0 1 1 3.3 2.3c-.7.4-1 .9-1 1.7M12 16.5h.01"/>',
    'inbox': '<path d="M4 13.5 6.5 5h11L20 13.5V19H4z"/><path d="M4 13.5h4.5l1 2h5l1-2H20"/>',
    'instagram': '<rect x="4" y="4" width="16" height="16" rx="4.5"/><circle cx="12" cy="12" r="3.6"/><path d="M16.6 7.4h.01"/>',
    'text': '<path d="M5 6.5h14M5 11h14M5 15.5h9"/>',
    'wifi': '<path d="M3.5 9.5a12.5 12.5 0 0 1 17 0M6.7 13a8 8 0 0 1 10.6 0M9.8 16.3a3.4 3.4 0 0 1 4.4 0"/><path d="M12 19.5h.01"/>',
    'home': '<path d="M4 10.5 12 4l8 6.5V19a1 1 0 0 1-1 1h-4.5v-5.5h-5V20H5a1 1 0 0 1-1-1z"/>',
    'cash': '<rect x="3" y="6.5" width="18" height="11" rx="2"/><circle cx="12" cy="12" r="2.5"/>',
}

BLOB = {
    'wordmark': 'b8d6e405474c2bf8ef4006b14e097157',
    'ana': '8a5ef4d15cc3eb92d6936916766335c9',
    'bianca': 'da6d377dae3828f01366be0b98eaa9c0',
    'carla': 'a15579c80eb292c9ad6f26b3450d5e51',
    'juliana': '570788ce9a04870dd0f9634b00349181',
    'marina': '872958403a543032fc8a015fb1f1a138',
    'cover': 'de26012a4c7e1678dc1f5cf528f63e03',
    'esc': 'c1f67ab20515826b8ae83b71be7b8d0e',
    'escova': '1e17ff6f61ac501d2737aef8bbffa321',
    'prog': 'a266d11d449e77b6f256956233a15ba9',
    'mani': '2ddbe10b7ecdd2630ba352f259aae89a',
    'along': '8910be535869b1064a807ed21305460f',
    'cabelo': 'bcfeb3a8a0247d8a58cc782e592ef9d9',
    'unhas': '2457d6f87fac50b0af0918a39521e550',
    'sobr': '5253eb4c9c68d5c83701cf2e3a9ccb0d',
    'estetica': '2c274c3927c9271405dc3188f15d42ea',
    'esp1': '81bdbce4d464cb5acd51d9047b4cc1ec',
    'esp2': '62b3325a8415a39db42f16b5c5f77953',
    'esp3': 'ef305a0250230bc184b061234497de8c',
    'pa1': '4cfe5087543130930e4e85dc742c62cc',
    'pa2': '68e37591f8ce7bf17e1dd46cd9d964ef',
    'pa3': 'dde8a288a5dca9655c190bc65cdf0acc',
    'pa4': '5c7a7fb38c179884c788de1b60256807',
    'pa5': '44fbc7b8b63c97586821d58688a76b4f',
    'pa6': 'd51b0bb9c555560a8be09c87d654abd8',
    'av1': 'a9de329b710f19e0e9becf6a5289d295',
    'av2': 'a08e5fd0d3d6baaa7bff6b777fc73569',
    'ent1': '2b46daf1c042d64b8942874fa67a7c59',
    'ent2': 'a03d1d3dde525ff91e4729e34db64232',
    'ent3': '1feef5153e0419d2718f6f71d2edf349',
}


def src(key):
    return f'/_blob/{BLOB[key]}'


def ico(name, size=20, color=None, style=''):
    c = f'color:{color};' if color else ''
    return (f'<svg class="hz-ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" '
            f'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" '
            f'style="width:{size}px;height:{size}px;display:block;flex:none;{c}{style}">{ICONS[name]}</svg>')


def btn(text, kind='pri', icon=None, sm=False, href='#', style='', label=None, cls=''):
    i = ico(icon, 20) if icon else ''
    lab = f' aria-label="{label}"' if label else ''
    st = f' style="{style}"' if style else ''
    return f'<a class="btn {"sm " if sm else ""}{kind} {cls}" href="{href}"{lab}{st}>{i}{text}</a>'


def spin_btn(text, kind='pri', style=''):
    return (f'<span class="btn {kind}" aria-busy="true" style="{style}"><i class="spin" aria-hidden="true"></i>{text}</span>')


def tag(text, kind='mute', icon=None):
    i = ico(icon, 14) if icon else ''
    return f'<span class="tag {kind}">{i}{text}</span>'


def note(html, kind='info', icon=None, style=''):
    icon = icon or {'info': 'info', 'warn': 'warn', 'err': 'alert', 'ok': 'check-c'}[kind]
    cls = {'info': 'n-info', 'warn': 'n-warn', 'err': 'n-err', 'ok': 'n-ok'}[kind]
    st = f' style="{style}"' if style else ''
    role = ' role="alert"' if kind == 'err' else ''
    return f'<div class="note {cls}"{role}{st}>{ico(icon, 20)}<div>{html}</div></div>'


def logo(size=32, fs=12, ini='BF', color=ACC):
    return (f'<span class="logo" aria-hidden="true" style="width:{size}px;height:{size}px;border-color:{color};'
            f'color:{color};font-size:{fs}px;line-height:1;">{ini}</span>')


def photo(key, size=40, ring=True, alt=''):
    r = ' ring' if ring else ''
    return f'<img class="ph{r}" src="{src(key)}" alt="{alt}" style="width:{size}px;height:{size}px;">'


def initials(ini, size=40, fs=14):
    return f'<span class="ini" aria-hidden="true" style="width:{size}px;height:{size}px;font-size:{fs}px;line-height:1;">{ini}</span>'


SIDE_ITEMS = [
    ('services', 'Serviços', 'scissors', 'V2-NGW-07-Servicos.dc.html'),
    ('team', 'Equipe', 'users', 'V2-NGW-09-Equipe.dc.html'),
    ('hours', 'Horários', 'clock', 'V2-NGW-11-Horarios.dc.html'),
    ('timeoff', 'Folgas', 'cal-x', 'V2-NGW-12-Folgas.dc.html'),
    ('rules', 'Regras', 'sliders', 'V2-NGW-13-Regras.dc.html'),
    ('identity', 'Identidade e fotos', 'palette', 'V2-NGW-14-Identidade.dc.html'),
]


def topbar(nav='salon', role='dona', decide=7, live=False, clients=False):
    """Desk top bar of the salon shell (NGW-06): Agenda, Avaliações, Para decidir, Salão."""
    def nv(key, text, href, extra=''):
        on = ' on' if nav == key else ''
        cur = ' aria-current="page"' if nav == key else ''
        return f'<a class="nv{on}" href="{href}"{cur}>{text}{extra}</a>'
    items = [nv('agenda', 'Agenda', 'V2-NGW-03-Agenda-dia.dc.html')]
    if clients:  # spec 008 adds "Clientes" to the shell
        items.append(nv('clients', 'Clientes', 'V2-NGW-24-Clientes.dc.html'))
    items += [nv('reviews', 'Avaliações', 'V2-NGW-05-Avaliacoes.dc.html', '<span class="cnt" aria-label="3 sem resposta">3</span>')]
    if role in ('dona', 'gerencia') and decide is not None:
        extra = f'<span class="cnt" aria-label="{decide} horários para decidir">{decide}</span>' if decide else ''
        items.append(nv('decide', 'Para decidir', 'V2-NGW-17-Para-decidir.dc.html', extra))
    items.append(nv('salon', 'Salão', 'V2-NGW-07-Servicos.dc.html'))
    who = {'dona': ('MA', 'Marina Alves', 'Dona'), 'gerencia': ('RL', 'Renata Lopes', 'Gerência e recepção'),
           'pro': ('BI', 'Bianca', 'Profissional'), 'suporte': ('HS', 'Suporte Horélia', 'Acesso aberto')}[role]
    livehtml = '<span class="live"><i></i>Ao vivo</span>' if live else ''
    return (f'<header class="bar"><img class="wm" src="{src("wordmark")}" alt="Horélia"><span class="prod">Negócios</span>'
            f'<span class="sep"></span><a class="salon" href="V2-NGW-02-Escolher-o-salao.dc.html" aria-label="Salão: Studio Bela Flor. Trocar de salão">'
            f'{logo()}<span class="lbl" style="font-size:14px;line-height:20px;">Studio Bela Flor</span>{ico("chev-d", 18, "#6B3B52")}</a>'
            f'<span class="sep"></span><nav class="nav" aria-label="Seções do salão">{"".join(items)}</nav><span class="grow"></span>{livehtml}'
            f'<a class="me" href="#" aria-label="{who[1]}, {who[2].lower()}. Abrir o menu da conta">{initials(who[0], 32, 12)}'
            f'<span class="col"><span class="b14 sb">{who[1]}</span><span class="cap mut">{who[2]}</span></span>{ico("chev-d", 18, "#6B3B52")}</a></header>')


def sidenav(active, ro=False):
    rows = ['<span class="ovl">Salão</span>']
    for key, text, icon, href in SIDE_ITEMS:
        on = ' on' if key == active else ''
        cur = ' aria-current="page"' if key == active else ''
        rows.append(f'<a class="si{on}" href="{href}"{cur}>{ico(icon, 20)}{text}</a>')
    if ro:
        rows.append(f'<span class="grow"></span><div class="note n-info" style="font-size:12px;line-height:16px;padding:10px 12px;">{ico("lock", 18)}<div>{ro}</div></div>')
    return f'<nav class="side" aria-label="Salão">{"".join(rows)}</nav>'


def desk(content, side='services', nav='salon', role='dona', banner='', decide=7, side_ro=False, overlay=''):
    return (f'<main class="scr desk">{topbar(nav, role, decide)}{sidenav(side, side_ro)}'
            f'<div class="main">{banner}{content}</div>{overlay}</main>')


def banner(kind):
    if kind == 'suspended':
        return (f'<div class="banner bn-warn" role="status">{ico("warn", 20)}<div><strong>Seu salão está suspenso.</strong> '
                f'As mudanças aparecem quando ele voltar.</div><span class="grow"></span>'
                f'<a class="lk" href="#">Falar com a Horélia{ico("ext", 18)}</a></div>')
    if kind == 'closed':
        return (f'<div class="banner bn-mute" role="status">{ico("lock", 20)}<div><strong>Salão encerrado: só consulta.</strong> '
                f'Nada daqui pode ser mudado.</div></div>')
    if kind == 'review':
        return (f'<div class="banner bn-info" role="status">{ico("hourglass", 20)}<div><strong>Seu salão está em análise.</strong> '
                f'Pode mudar tudo à vontade: nada aparece para as clientes até a Horélia aprovar.</div></div>')
    if kind == 'support':
        return (f'<div class="banner bn-info" role="status">{ico("shield", 20)}<div><strong>Acesso de suporte aberto pelo salão.</strong> '
                f'Você vê tudo e não muda nada.</div></div>')
    return ''


def page_head(title, right='', sub=''):
    s = f'<span class="b14 mut">{sub}</span>' if sub else ''
    return f'<div class="ph-h"><div class="col"><h1 class="pf t22">{title}</h1>{s}</div><span class="grow"></span>{right}</div>'


def ro_badge(text='Só consulta'):
    return f'<span class="ro">{ico("lock", 14)}{text}</span>'


def phone(content, top=None, tabs=None, bottom=''):
    """Phone screen. top: html of the 56px row. tabs: active key for the nav row."""
    t = top if top is not None else phone_salon_row()
    tb = phone_tabs(tabs) if tabs else ''
    return (f'<main class="scr phone"><div style="height:47px;flex:none;"></div>{t}{tb}'
            f'<div class="col" style="flex:1;min-height:0;overflow:hidden;">{content}</div>{bottom}</main>')


def phone_salon_row(avatar='MA'):
    av = initials(avatar, 32, 12) if avatar != 'bianca' else f'<img class="ph" src="{src("bianca")}" alt="" style="width:32px;height:32px;">'
    return (f'<div class="row" style="height:56px;padding:0 12px 0 16px;gap:8px;flex:none;"><a class="salon" href="#" aria-label="Salão: Studio Bela Flor. Trocar de salão" style="padding-left:0;">'
            f'{logo()}<span class="lbl" style="font-size:16px;line-height:24px;">Studio Bela Flor</span>{ico("chev-d", 18, "#6B3B52")}</a>'
            f'<span class="grow"></span><a class="icb" href="#" aria-label="Abrir o menu da conta">{av}</a></div>')


def phone_tabs(active, decide=7, role='dona'):
    def nv(key, text, extra=''):
        on = ' on' if key == active else ''
        cur = ' aria-current="page"' if key == active else ''
        return f'<a class="nv{on}" href="#" style="height:48px;"{cur}>{text}{extra}</a>'
    items = [nv('agenda', 'Agenda'), nv('reviews', 'Avaliações', '<span class="cnt" aria-label="3 sem resposta">3</span>')]
    if role != 'pro':
        items.append(nv('decide', 'Para decidir', f'<span class="cnt" aria-label="{decide} horários para decidir">{decide}</span>'))
    items.append(nv('salon', 'Salão'))
    return (f'<nav class="nav" aria-label="Seções do salão" style="height:48px;padding:0 16px;margin:0;gap:14px;border-bottom:1px solid #EBDDDC;flex:none;">'
            f'{"".join(items)}</nav>')


def phone_inner_top(title, back_label='Voltar para Salão', right=''):
    return (f'<div class="row" style="height:56px;padding:0 12px 0 4px;gap:4px;flex:none;border-bottom:1px solid #EBDDDC;">'
            f'<a class="icb" href="#" aria-label="{back_label}">{ico("back", 24)}</a>'
            f'<span class="lbl grow">{title}</span>{right}</div>')


def state(title, text, icon, button='', size=120):
    b = f'<div style="margin-top:20px;">{button}</div>' if button else ''
    return (f'<div class="hz-st"><div class="hz-ill" aria-hidden="true"><i class="h"></i><i class="c">{ico(icon, 34)}</i>'
            f'<i class="d1"></i><i class="d2"></i><i class="d3"></i></div><h3>{title}</h3><p>{text}</p>{b}</div>')


def sk(w, h=12, r=8, style=''):
    return f'<span class="sk" style="width:{w};height:{h}px;border-radius:{r}px;{style}"></span>'


def sk_rows(n=3, thumb=True, pad='14px 20px'):
    rows = []
    for i in range(n):
        th = sk('48px', 48, 12, 'flex:none;') if thumb else ''
        rows.append(f'<div class="row" style="gap:14px;padding:{pad};{"border-top:1px solid #EBDDDC;" if i else ""}">{th}'
                    f'<div class="col grow" style="gap:8px;">{sk("46%", 14)}{sk("68%", 10)}</div>{sk("72px", 24, 12, "flex:none;")}</div>')
    return ''.join(rows)


def labeled(label, inner, style=''):
    return f'<section class="col" style="{style}"><h2 class="sheetlbl">{label}</h2>{inner}</section>'


def field(label, value, hint='', state='', icon=None, unit='', style='', err='', counter='', lbl_id=None):
    cls = {'focus': ' focus', 'bad': ' bad', '': ''}[state]
    i = ico(icon, 20) if icon else ''
    u = f'<span class="unit">{unit}</span>' if unit else ''
    h = ''
    if err:
        h = f'<div class="hint"><span class="err-t">{ico("warn", 14)}{err}</span><span>{counter}</span></div>'
    elif hint or counter:
        h = f'<div class="hint"><span>{hint}</span><span>{counter}</span></div>'
    return (f'<div class="fl" style="{style}"><span class="lb">{label}</span><div class="inp{cls}">{i}<span class="grow">{value}</span>{u}</div>{h}</div>')


def select(label, value, hint='', style='', icon=None, state=''):
    i = ico(icon, 20) if icon else ''
    bad = ' style="border:1.5px solid #A3262E"' if state == 'bad' else ''
    h = f'<div class="hint"><span>{hint}</span></div>' if hint else ''
    return (f'<div class="fl" style="{style}"><span class="lb">{label}</span><div class="sel"{bad}>{i}<span class="grow">{value}</span>{ico("chev-d", 20)}</div>{h}</div>')


def checkbox(on=True):
    return f'<span class="chk{" on" if on else ""}" aria-hidden="true">{ico("check", 16) if on else ""}</span>'


def switch(on=True):
    return f'<span class="sw{" on" if on else ""}" aria-hidden="true"></span>'


def toast(text, action=''):
    a = f'<a class="lk" href="#" style="color:#FAD8E2;">{action}</a>' if action else ''
    return f'<div class="toast" role="status">{ico("check-c", 20)}<span class="grow">{text}</span>{a}</div>'


def doc(name, title, body, w, h, extra_css=''):
    html = f'''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600&family=Playfair+Display:wght@600&display=swap" rel="stylesheet">
<style>
{BASE_CSS}
{EXTRA_CSS}{extra_css}
</style>
</helmet>
{body}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>
'''
    with open(os.path.join(OUT, name), 'w') as f:
        f.write(html)
    BOARDS.append((name, title, w, h))


BOARDS = []


def sheet(body, cols='1fr 1fr 1fr', style=''):
    """A 1280x800 board of labeled variants on the off-white background."""
    return f'<main class="scr desk"><div class="board" style="grid-template-columns:{cols};{style}">{body}</div></main>'


def sheet_phone(body, style=''):
    return f'<main class="scr phone"><div class="board" style="grid-template-columns:1fr;padding:24px 20px;{style}">{body}</div></main>'


# --- appointment rows used by the previews (NGW-16/17) --------------------------
APPTS = [
    ('Seg, 08/12', '10:00', 'Fernanda Lima', 'Extensão de cílios fio a fio'),
    ('Qua, 10/12', '14:30', 'Camila Rocha', 'Extensão de cílios fio a fio'),
    ('Sex, 12/12', '09:00', 'Luana Martins', 'Lash lifting'),
    ('Sáb, 13/12', '11:00', 'Débora Nunes', 'Manutenção de cílios'),
]


def appt_row(day, time, client, service, pro='Juliana', right='', tagx=''):
    t = f'<div class="tags">{tagx}</div>' if tagx else ''
    return (f'<div class="ap"><div class="when col"><span class="b14 sb">{day}</span><span class="cap mut">{time}</span></div>'
            f'<div class="col grow"><span class="b14 sb">{client}</span><span class="meta" style="margin-top:0;">{service} · com {pro}</span>{t}</div>{right}</div>')
