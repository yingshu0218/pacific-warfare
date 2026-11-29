# QJ04: south harbor and larger main island

Open `scenes/qingjia/qj04_island.tscn` and run the current scene. The camera menu includes
**主岛俯视 · 西部腹地**, **南港 · 主港与两座码头** and **东湾 · 小码头**.
The two map-review cameras hide only the local cloud layer and use a farther near plane
so the airport markings remain visible at map scale. The other presets retain the clouds.

- Main-island horizontal polygon area: 4,619,389.575 → 9,238,778.449 m².
  The new land is concentrated in the west and northwest; the three satellite islands
  and the house and runway footprints are unchanged. Added ridges and a coastal lowland
  fill the new area without scaling existing buildings or infrastructure.
- The south-shore harbor has two independent 218 m concrete faces, split between
  freight and fleet berths. Their platforms total 51,884 m² (not including backland yards).
  A new road joins the existing town roads without crossing the airfield.
- Removed the east-bay cargo apron, service pier, and long concrete front. The smaller
  local landing has about 56 m of frontage, a short timber landing, and two fishing boats.
- Scope is the QJ04 environment scene. No change to vessel routing, AI, or scenarios.

Verified with the QJ04 Godot port, island, airfield and shore-prop tests and native
before/after captures on identical camera positions. The area test checks against the
previous polygon area and checks that the smaller islands remain separate.
