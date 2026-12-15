"""Save Part A's exact prompts and scope, preserving historical source documents."""
from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
OLD = REPO / 'art_drafts/town_hub_2026-12-12'
doc = (OLD/'codex_town_hub.md').read_text()
new = (REPO/'art_drafts/codex_prompts_town_anim_2026-12-15.md').read_text()
style = re.search(r'共用風格：\n\n```\n(.*?)\n```', new, re.S).group(1)
entries = []
for m in re.finditer(r'^(hub_\w+)｜([^\n]+)\n\s*```\n(.*?)\n```', doc, re.M|re.S):
    name, label, base = m.groups()
    if name == 'hub_master':
        continue
    w,h = map(int, re.search(r'轉成 (\d+)×(\d+)', label).groups())
    if name == 'hub_gate':
        base = 'Extract only the left foreground arched exit gatehouse in the supplied sunset reference: both stone piers, open arch, battlements and its immediate slate-roof watchtower, with the original orientation and silhouette. The arch shows the same dirt road continuing into dark-green forest, no sky or distant hills. Exclude the long diagonal upgradeable wall run. No wagon.'
    prefix = 'Use the attached APPROVED SUNSET MASTER as the exact camera, architecture, silhouette and lighting reference. This is an asset extraction task: preserve the existing town layout and building design, not a redesign. '
    if name == 'hub_backdrop':
        suffix = ' Preserve the reference canvas and all non-clickable background scenery exactly in place: upper-right castle, decorative houses, well and stalls, foreground framing, continuous stream and both existing bridges. Remove the independent left foreground arched gatehouse AND the long upgradeable wall, and all six clickable functional buildings including their equipment/logs/cranes and materials. Keep their places as continuous bare ground ready for overlays. Remove ALL flag cloth, flames, smoke, birds, water highlights, ripples and foam. Keep river shape and calm blue-grey water. Window openings may keep subtle static amber color. No new fog, new buildings or different camera. Full opaque 16:10 scene, no magenta. All elements must align with the supplied master when overlaid.'
        actual = prefix + base.replace('[共用風格]', style) + suffix
    else:
        suffix = f' {style} Drawn from exactly the same camera position, perspective and lighting as this building has in the reference image, the building alone, nothing else. Solid flat pure magenta background (#FF00FF) over the whole canvas, no shadow on the ground. It will be shrunk to {w}×{h} pixels: every detail must still be at least one thirtieth of the image wide. Complete silhouette, modest margin, no cropping. Match aspect ratio {w}:{h}. No surrounding ground plane, paved island, landscape, sky, neighboring buildings or new terrain. Attached workshop equipment or quarry rock is allowed only when specifically part of this asset. Keep grey slate roofs, natural timber and grey stone, subdued green accents, reduced-red soft sunset. No flag cloth, visible flames, smoke, birds, sparks, water highlights or ripples: these are reserved for later animations, not this task. Retain small static warm amber window color. No people, text, UI or grid.'
        if name.startswith('hub_wall_'):
            suffix += ' Only the diagonally receding long WALL RUN, not the independent foreground gatehouse: exclude its arch and piers and all gateway roofs. No new arches or doors.'
        actual = prefix + base + suffix
    states={
        'hub_workshop_lv0':'UNBUILT wagon workshop. Only 5 short wooden survey stakes, loose rope defining an empty footprint, a broken wheel lying flat and a tiny pile of four planks. Absolutely NO building, roof, shed, wall, posts taller than knee height, forge, wagon or tools rack. Most of the space is magenta. The empty plot is not a completed workshop.',
        'hub_lumberyard_lv0':'UNBUILT lumber yard. Only 3 short tree stumps, a few short wooden survey stakes and a sagging rope. Absolutely NO buildings, roofs, sheds, saw, waterwheel, stacked logs, workbenches or machinery. Most of the space is magenta. Only very low objects at the footprint.',
        'hub_lumberyard_lv1':'LEVEL 1 primitive lumber worksite. Only ONE simple wooden sawhorse, a small pile of three cut logs, a hand axe embedded in a low stump. NO building, roof, shed, waterwheel, powered machinery, tall posts or completed mill. Low simple tools and raw logs only.',
        'hub_lumberyard_lv2':'LEVEL 2 small primitive open-sided timber shed, a manual two-person saw pit and larger log stacks. One small grey slate canopy, no enclosed house. Absolutely NO waterwheel, powered sawmill, stream or advanced machinery; those are level 3 only. Smaller and simpler than the completed watermill in the reference.',
        'hub_quarry_lv1':'LEVEL 1 primitive quarry. A SMALL SHALLOW CUT in a low grey rock face, a few roughly cut blocks and ONE hand pickaxe leaning against the rock. Absolutely NO crane, shed, roof, loaded cart, hoist, deep stepped mine or advanced machinery. Those belong to higher levels. Shallow simple stone work only.'
    }
    if name in states:
        actual=f'Generate ONE isolated game asset. The attached master is STYLE, COLOR AND VIEWPOINT REFERENCE ONLY. Do NOT copy its completed buildings: this is an earlier construction state. {states[name]} {style} Match the local perspective at its site in the sunset master, grey stone and natural timber with reduced-red muted sunset lighting. No people, text, UI, flags, fire or smoke. Perfectly flat pure magenta #FF00FF background edge to edge, including all holes; no terrain island, paved base, ground plane, scenery or cast ground shadows. Keep every object complete with margin. Intended pixel conversion {w}x{h}; generate high-resolution illustration at aspect {w}:{h}, readable simple shapes.'
    entries.append(dict(name=name,label=label,width=w,height=h,source_text=base,prompt=actual))
assert len(entries) == len({e['name'] for e in entries}) == 23, len(entries)
plan = dict(part='A',issue=271,source='art_drafts/codex_prompts_town_anim_2026-12-15.md',specs='art_drafts/town_hub_2026-12-12/codex_town_hub.md',reference='source/hub_master_sunset.png',items=entries)
(ROOT/'plan_A.json').write_text(json.dumps(plan,ensure_ascii=False,indent=2)+'\n')
(ROOT/'palette_hub.json').write_text(json.dumps({'colors':['#343846','#565769','#737281','#969099','#9E8A84','#BE9C8A','#D8AF8C','#E7BF91','#F4CB85','#D9AA67','#AA8270','#655A61']},indent=2)+'\n')
print('23 Part A prompts and reduced-red sunset palette saved')
