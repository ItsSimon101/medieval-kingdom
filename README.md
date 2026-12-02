# Alderford · Medieval Kingdom

Open project.godot in Godot 4.7.2 and press F5. A fresh village opens on the lane outside the Alders’ kitchen in late afternoon. Existing saves open at their saved hour.

**Walk.** Use WASD to move. Click once for mouse look, or use the arrow keys to turn and walk. Follow the market lane down to the wooden footbridge. At closing time Edith packs a crate, the striped awning rolls back, and Oren goes home. M toggles sound. The controls fade as you walk.

**Govern.** Press Tab or Esc to return to the overhead view. Click a worker or building, place public works, save, pause, or change speed. Scroll to zoom, right-drag to orbit and middle-drag to pan. Tab or **Walk the lane** returns you to where you were standing. One day takes 24 seconds at normal governance speed. Walking slows the same simulation to give you time to explore.

![Alderford at street level in Godot](art/homecoming.jpg)

Oren Alder harvests the field, puts 30% of its grain into crown stores, reserves 10% at home and carries the rest to market. Visiting merchants pay one copper per grain on delivery, with 30% of that payment going to the crown. Ada Moss cuts six timber per day and earns two copper per timber on delivery. Edith Reed runs the stall, holds the goods for the merchants, then earns one copper per ten units (rounded up) when the order ships. Thirty copper make a silver and thirty silver a gold.

## MegaKit trial

The red-tiled Alder farmhouse and Reed market use modular models from Quaternius’ Medieval Village MegaKit (Standard, CC0). Open AlderFarmhouse.tscn or ReedMarket.tscn in assets/megakit to rearrange individual walls, windows, roof sections or crates. The market keeps the village’s striped awning and produce. Select either building to inspect its household.

## Village art

![Alderford with the completed public works](art/alderford.jpg)

Art preview rendered in Blender from the playable village meshes. The granary, timber yard, mill and barn are shown together. A fresh game starts with its original households and open building sites.

## Construction & ownership

A fresh village starts with 36 copper. Choose a granary, timber yard or mill, then click an open gold site. Each costs 36 copper. Choose the same project again to cancel placement. Taxes can finance the other projects later. Click a completed public building or private barn to inspect its ownership, funding and effect.

* The granary stores the saleable grain from odd-numbered days. Oren takes it there instead of to market. On the next day he delivers both harvests and earns an extra copper per five stored grain.
* The timber yard changes Ada’s route and doubles daily output from six timber to twelve.
* The mill adds 50 grain to each harvest. The seed petition still costs 30 grain and adds another 50.
* With 84 copper saved, the Alders commission a barn from Ada’s next timber delivery. The family pays Moss 12 copper for six timber and pays 72 copper for labour. Watch for the frame beside the farm. It opens at the next morning harvest and adds ten grain per harvest.

Save and Load preserve the clock, stock, construction and payments. Older villages keep their existing treasury, mills and barns. A previously built barn retains its original 84-copper contract.

See medieval-kingdom-roadmap for the longer plan.
