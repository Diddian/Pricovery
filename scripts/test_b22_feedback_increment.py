"""Portable B22 follow-up acceptance using exact source; no website actions."""
from pathlib import Path
import sys
p=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'Palladium/Views/ContentView.swift'
s=p.read_text()
header=s.split('private var feedHeader:',1)[1].split('private func action(',1)[0]
menu=s.split('private func more(_ clip:',1)[1].split('@State private var expandedDescriptionID',1)[0]
browser=s.split('private struct PricoveryInterestBrowser:',1)[1].split('// A manual visit does not run discovery',1)[0]
reaction=s.split('private func interest(',1)[1].split('private func contextHeader',1)[0]
checks={
"top right globe directly opens current source, not add or search":'DiscoverTool(help:"Open original site"' in header and 'model.openOriginal(clip,owner:owner)' in header and 'DiscoverTool(help:"Sources and priority"' not in header and 'DiscoverTool(help:"Search tags"' not in header and 'DiscoverTool(help:"Add website"' not in header,
"add source and search remain accessible in menu":'Button("Add source"' in header and 'Button("Search tags"' in header and 'Button("Sources"' in header,
"only images expose reversible hide images action":'if clip.isImage {\n                    Toggle(isOn:Binding(' in menu and 'Label("Hide images for this source",systemImage:"eye.slash")' in menu and 'model.setImagesHidden($0,for:url)' in menu,
"redundant share and website feedback removed from more menu":'ShareLink' not in menu and 'Website feedback' not in menu and 'Open Original' not in menu,
"heart and thumb own re-identification":'feedbackAction(clip,positive:true' in s and 'feedbackAction(clip,positive:false' in s and 'Identify Interested control' in s and 'Identify Not interested control' in s,
"existing negative lesson opens manual site before hiding":'(!positive || lesson.taughtSelector == nil || lesson.signature == nil)' in reaction and 'showFeedbackLesson(lesson,clip:clip,excludeClip:!positive)' in reaction,
"typed control path uses canonical body selector":'static func controlPath' in s and 'body:nth-of-type(1) > ' in s and 'PricoveryInterestVisit.controlPath(item.selector)' in browser,
"typed query finds control labels":'Search button text' in browser and '"searchText":controlQuery' in browser and "q&&kind!=='text'&&!label.toLocaleLowerCase().includes(q)" in s,
"unretained original still opens source fallback":'fallback.sourceFallback = true' in reaction and 'present(fallback)' in reaction,
"manual fallback never teaches automated website click":'manualSourceControl ? nil : target.signature' in browser and 'No such button' in browser,
"automatic like safety remains strict":'controlMatches(nodes[0])' in s and "state==='false')node.click()" in s and 'requireHit' not in s,
}
for name,p in checks.items():print(('PASS ' if p else 'FAIL ')+name)
print(f'{sum(checks.values())}/{len(checks)} B22 follow-up contracts')
sys.exit(not all(checks.values()))
