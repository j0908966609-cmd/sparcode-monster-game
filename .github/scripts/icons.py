"""進度網頁用的小圖示（SVG）。

line()：介面圖示，24 格、線寬 1.75、圓角端點（照 Sparcode 設計系統的圖示規格），顏色跟著文字。
sprite()：遊戲裡的東西，顏色和形狀照 view/draw.gd 的畫法，放在草地色的小方塊上，
看起來跟遊戲裡一樣。遊戲換成正式美術後，這裡也要跟著換。
新的武器、敵人、塔還沒畫圖示時，會顯示名字的第一個字。
"""

import html

LINE = {
    # 狀態（部分取自設計系統的 Icon 元件）
    "circle": "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z",
    "check-circle": "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M8.2 12.3l2.6 2.6 5-5.2",
    "alert-circle": "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M12 7.5v5.5 M12 16.4v.1",
    "clock": "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M12 7.5V12l3 2",
    "edit": "M4 20h4L19 9a2.1 2.1 0 0 0-3-3L5 17z M14 8l2.5 2.5",
    "eye-off": "M3 3l18 18 M10.6 6.1A9.8 9.8 0 0 1 12 6c6 0 9.5 6 9.5 6a17 17 0 0 1-3 3.6 M6.6 7.6A17 17 0 0 0 2.5 12s3.5 6 9.5 6a9 9 0 0 0 4-1",
    # 類別
    "game": "M7 8h10a4 4 0 0 1 4 4v3a3 3 0 0 1-5.4 1.8L14.5 15h-5l-1.1 1.8A3 3 0 0 1 3 15v-3a4 4 0 0 1 4-4z M8 11v3 M6.5 12.5h3 M15.5 11.5v.1 M17.5 13.5v.1",
    "tool": "M8.5 7l-5 5 5 5 M15.5 7l5 5-5 5",
    "plan": "M14 3.5H7a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8.5z M14 3.5v5h5 M8.5 13h7 M8.5 16.5h5",
    # 遊戲規則
    "sun": "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8z M12 2.5v2 M12 19.5v2 M2.5 12h2 M19.5 12h2 M5.3 5.3l1.4 1.4 M17.3 17.3l1.4 1.4 M5.3 18.7l1.4-1.4 M17.3 6.7l1.4-1.4",
    "moon": "M19.5 14.5A8 8 0 1 1 9.5 4.5a6.5 6.5 0 0 0 10 10z",
    "flag": "M5 21V4 M5 4h12l-2.5 4.5L17 13H5",
    "slot": "M5 20V9 M19 20V9 M5 9h14 M5 9V5.5h3V9 M10.5 9V5.5h3V9 M16 9V5.5h3V9 M3.5 20h17 M10 20v-4.5h4V20",
    "sword": "M19.5 4.5l-10 10 M19.5 4.5H15 M19.5 4.5V9 M6 12l6 6 M9 15l-4.5 4.5",
    # 內容量的項目
    "hero": "M12 4a4 4 0 1 0 0 8a4 4 0 1 0 0-8z M4.5 20.5a7.5 7.5 0 0 1 15 0",
    "passive": "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z M12 16.5v-9 M8 11l4-4 4 4",
    "tower": "M7 20.5V10 M17 20.5V10 M6 10h12 M6 10V6h2.5v2 M10.75 10V6h2.5v4 M15.5 10V6H18v4 M4.5 20.5h15 M10 20.5V16h4v4.5",
    "enemy": "M12 3.5a7 7 0 0 0-7 7v3.5l2 2v4h10v-4l2-2v-3.5a7 7 0 0 0-7-7z M9.2 11.5v.1 M14.8 11.5v.1 M10.5 19.5v-2.5 M13.5 19.5v-2.5",
    "boss": "M4 18.5h16 M4.5 18.5L3.5 7.5l5 4L12 5l3.5 6.5 5-4-1 11",
    "unlock": "M6 11h12v9.5H6z M8.5 11V8a3.5 3.5 0 0 1 6.9-.9",
}

CONTENT_ICON = {"英雄": "hero", "局外解鎖": "unlock", "武器": "sword", "被動技能": "passive", "塔": "tower",
                "敵人": "enemy", "頭目": "boss"}


def line(name, size=16, cls="ic"):
    d = LINE.get(name, LINE["alert-circle"])
    return (f'<svg class="{cls}" width="{size}" height="{size}" viewBox="0 0 24 24" aria-hidden="true">'
            f'<path d="{d}"/></svg>')


# ---------------- 遊戲裡的東西 ----------------

EYES = '<circle cx="8.7" cy="10.4" r="1.9" fill="#8ff0ff"/><circle cx="15.3" cy="10.4" r="1.9" fill="#8ff0ff"/>'
SHADOW = '<ellipse cx="12" cy="20" rx="8" ry="2.4" fill="rgba(0,0,0,.25)"/>'

SPRITES = {
    # 敵人：顏色照 draw.gd 的 enemy()
    "爬行者": SHADOW + '<circle cx="12" cy="12" r="7.5" fill="#6a3c8e"/>' + EYES,
    "重甲": SHADOW + '<rect x="3.5" y="3.5" width="17" height="17" fill="#3b2350"/>' + EYES,
    "衝鋒者": SHADOW + '<circle cx="12" cy="12" r="8" fill="#b0405a"/>' + EYES,
    "吐酸者": SHADOW + '<circle cx="12" cy="12" r="8" fill="#4f8a3a"/>' + EYES
              + '<circle cx="19.5" cy="15" r="2" fill="#b6ff3a"/>',
    # 分裂者：中間的裂縫表示死掉會裂成兩隻
    "分裂者": SHADOW + '<circle cx="12" cy="12" r="8" fill="#c27ad6"/>' + EYES
              + '<path d="M12 4.5l-1.5 4 3 3.5-3 3.5 1.5 4" stroke="#6a3c8e" stroke-width="1.4" fill="none"/>',
    # 自爆蟲：外面的紅圈是爆炸範圍
    "自爆蟲": SHADOW + '<circle cx="12" cy="12" r="9.5" stroke="#ff5940" stroke-width="1.5" stroke-dasharray="2.5 2" fill="none"/>'
              '<circle cx="12" cy="12" r="6" fill="#ff6a3d"/>' + EYES,
    # 治療者：外面的綠圈是補血範圍
    "治療者": SHADOW + '<circle cx="12" cy="12" r="9.5" stroke="#80ff99" stroke-width="1.5" fill="none"/>'
              '<circle cx="12" cy="12" r="7" fill="#5fd08a"/>' + EYES
              + '<path d="M12 14v5 M9.5 16.5h5" stroke="#f4ecd8" stroke-width="1.6"/>',
    "角獸": SHADOW + '<path d="M7.5 8L5 2.5 9.5 6.5z M16.5 8L19 2.5 14.5 6.5z" fill="#f1e3c4"/>'
            '<circle cx="12" cy="12.5" r="7.5" fill="#a8553a"/>' + EYES,
    "角獸王": SHADOW + '<path d="M6 8L2.5 1 9 5.5z M18 8l3.5-7L15 5.5z" fill="#f1e3c4"/>'
              '<circle cx="12" cy="12.5" r="9" fill="#8a2b2b"/>' + EYES,
    # 塔：照 draw.gd 的 beast()，上面的黃點是等級
    "箭塔": '<rect x="7" y="7" width="10" height="13" fill="#d9d2c3"/><rect x="7" y="3.5" width="2.6" height="2.6" fill="#ffd45e"/>'
            '<path d="M12 9.5v7 M10 11.5l2-2 2 2" stroke="#5c5f6b" stroke-width="1.5" fill="none"/>',
    "砲塔": '<rect x="7" y="7" width="10" height="13" fill="#5c5f6b"/><rect x="7" y="3.5" width="2.6" height="2.6" fill="#ffd45e"/>'
            '<circle cx="12" cy="13" r="2.6" fill="#14101c"/>',
    "冰霜塔": '<rect x="7" y="7" width="10" height="13" fill="#8fd8ff"/><rect x="7" y="3.5" width="2.6" height="2.6" fill="#ffd45e"/>'
              '<path d="M12 9.5v7 M9 11.2l6 3.6 M9 14.8l6-3.6" stroke="#2f6f9a" stroke-width="1.4" stroke-linecap="round"/>',
    "雷塔": '<rect x="7" y="7" width="10" height="13" fill="#b98cff"/><rect x="7" y="3.5" width="2.6" height="2.6" fill="#ffd45e"/>'
            '<path d="M13 8.5l-3.5 5.5h2.5l-1 4.5 3.5-6h-2.5z" fill="#ffd45e"/>',
    # 武器
    "飛刀": '<path d="M5 19L15.5 8.5l3-4-4 3L4 18z" fill="#e8ecf2"/><path d="M5 19l2.5-2.5" stroke="#8a6a45" stroke-width="2.5"/>',
    "旋斧": '<circle cx="12" cy="12" r="3.5" fill="#4aa3ff"/><circle cx="12" cy="12" r="8" stroke="rgba(255,255,255,.35)" '
            'stroke-dasharray="2 2" fill="none"/><rect x="16" y="5" width="5" height="5" fill="#c9ced8"/>'
            '<rect x="3" y="14" width="5" height="5" fill="#c9ced8"/>',
    "落雷": '<path d="M13.5 2L6 13h5l-1.5 9L18 10.5h-5.5z" fill="#ffd45e"/>',
    "火環": '<circle cx="12" cy="12" r="7.5" fill="rgba(255,190,80,.35)" stroke="#ff9a33" stroke-width="2.5"/>'
            '<circle cx="12" cy="12" r="2.5" fill="#4aa3ff"/>',
    "長矛": '<path d="M3.5 20.5L17 7" stroke="#c9a66b" stroke-width="2.2"/><path d="M15 5l6-2-2 6z" fill="#e8ecf2"/>',
    "連鎖閃電": '<path d="M4 6l6 5-3 2 7 6 M14 19l2-5 4 1" stroke="#9fe3ff" stroke-width="2" fill="none" stroke-linejoin="round"/>'
                '<circle cx="4" cy="6" r="2" fill="#6a3c8e"/><circle cx="20" cy="15" r="2" fill="#6a3c8e"/>',
    "毒池": '<ellipse cx="12" cy="14" rx="9" ry="6" fill="rgba(115,230,64,.35)" stroke="#8cff4d" stroke-width="1.5"/>'
            '<circle cx="9" cy="13" r="1.4" fill="#8cff4d"/><circle cx="14.5" cy="15.5" r="1" fill="#8cff4d"/>',
    "寒霜": '<path d="M12 3v18 M4.2 7.5l15.6 9 M4.2 16.5l15.6-9" stroke="#9fe3ff" stroke-width="2" stroke-linecap="round"/>',
    # 被動技能
    "力量": '<path d="M12 4.5l2.2 4.6 5 .7-3.6 3.5.9 5-4.5-2.4-4.5 2.4.9-5-3.6-3.5 5-.7z" fill="#ff7a5a"/>',
    "腳程": '<path d="M5 7l5 5-5 5 M12 7l5 5-5 5" stroke="#7dff6a" stroke-width="2.4" fill="none" '
            'stroke-linecap="round" stroke-linejoin="round"/>',
    "磁力": '<path d="M7 5v7a5 5 0 0 0 10 0V5" stroke="#ff5a5a" stroke-width="3.5" fill="none"/>'
            '<path d="M7 5v3 M17 5v3" stroke="#e8ecf2" stroke-width="3.5"/>',
    "護甲": '<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z" fill="#c9ced8"/>'
            '<path d="M12 3v18c-4-2-7-5-7-10V6z" fill="#e8ecf2"/>',
    "急速": '<circle cx="12" cy="13" r="7.5" stroke="#ffd45e" stroke-width="2.2" fill="none"/>'
            '<path d="M12 13V8.5 M12 13l3.5 2 M10 3h4" stroke="#ffd45e" stroke-width="2.2" fill="none" stroke-linecap="round"/>',
    "回復": '<path d="M9.5 4.5h5v5h5v5h-5v5h-5v-5h-5v-5h5z" fill="#7dff6a"/>',
    # 局外解鎖（一局外的永久強化）
    "堅韌": '<path d="M12 20s-7-4.3-7-9.5A4 4 0 0 1 12 8a4 4 0 0 1 7 2.5C19 15.7 12 20 12 20z" fill="#7dff6a"/>',
    "利爪": '<path d="M6 19c1-6 3-10 7-13 M10 20c1-5 3-8 6-10 M14 20.5c1-3 2.5-5 4.5-6" stroke="#f1e3c4" stroke-width="2.2" '
            'fill="none" stroke-linecap="round"/>',
    "厚甲": '<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z" fill="#a2825a" stroke="#ffd45e" stroke-width="1.2"/>',
    "存糧": '<path d="M12 4l5 8-5 8-5-8z" fill="#59f28c"/><path d="M12 4l5 8h-10z" fill="#8cffb0"/>',
    "嗅覺": '<circle cx="12" cy="12" r="3" fill="#6ee7ff"/><circle cx="12" cy="12" r="7" stroke="#6ee7ff" '
            'stroke-dasharray="2 2.5" fill="none"/>',
    "重抽": '<path d="M18 9a6.5 6.5 0 0 0-11.5-1.5 M6 15a6.5 6.5 0 0 0 11.5 1.5" stroke="#ffd45e" stroke-width="2.4" '
            'fill="none" stroke-linecap="round"/><path d="M5 4v4h4 M19 20v-4h-4" stroke="#ffd45e" stroke-width="2.4" '
            'fill="none" stroke-linecap="round" stroke-linejoin="round"/>',
}


def sprite(name, size=32):
    body = SPRITES.get(name)
    if body is None:  # 還沒畫的新東西：顯示名字的第一個字
        body = (f'<text x="12" y="16.5" text-anchor="middle" font-size="12" font-weight="700" '
                f'fill="#f4ecd8">{html.escape(name[:1])}</text>')
    return (f'<svg class="sprite" width="{size}" height="{size}" viewBox="0 0 24 24" role="img" '
            f'aria-label="{html.escape(name)}">{body}</svg>')
