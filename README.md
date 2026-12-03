# Alderford · Medieval Kingdom

Open project.godot in Godot 4.7.2 and press F5. A fresh village opens on the lane outside the Alders’ kitchen in late afternoon. Existing saves open at their saved hour.

**Walk.** Use WASD to move. Click once for mouse look, or use the arrow keys to turn and walk. Follow the market lane down to the wooden footbridge. At closing time Edith packs a crate, the striped awning rolls back, and Oren goes home. M toggles sound. The controls fade as you walk.

**Govern.** Press Tab or Esc to return to the overhead view. Click a worker or building, place public works, save, pause, or change speed. Scroll to zoom, right-drag to orbit and middle-drag to pan. Tab or **Walk the lane** returns you to where you were standing. One day takes 24 seconds at normal governance speed. Walking slows the same simulation to give you time to explore.

![Alderford at street level in Godot](art/homecoming.jpg)

Oren Alder harvests the field, puts 30% of its grain into crown stores, reserves 10% at home and carries the rest to market. Visiting merchants pay one copper per grain on delivery, with 30% of that payment going to the crown. Ada Moss cuts six timber per day and earns two copper per timber on delivery. Edith Reed runs the stall, holds the goods for the merchants, then earns one copper per ten units (rounded up) when the order ships. Thirty copper make a silver and thirty silver a gold.

## Eastbank

Press **B** in either view to visit Eastbank. Press **C** for the census, or click a resident or owned home from above. Read a resident’s trade decision, savings and family record. The city chronicle records births, purchases and deaths.

Eastbank starts with 72 people in 24 homes. Each two village days count as a year of life. At 18, residents choose among six trades according to shortages, the number already working and their aptitude. They can change trades when demand shifts. Bread consumes grain and smiths use timber. Households shop at the exchange and sell surplus to visiting merchants.

Adults can live with relatives, start families, or buy land near home and work. A new house needs timber, stone, 30 copper and a 4-copper tax. The district has 78 plots. At 26, 36 and 52 developed plots, it gains market town, borough and city status, unlocking larger export orders. A civic hall opens at borough status. Children can inherit a deed or savings when a parent dies. These rules govern Eastbank alongside the original manor households.

[Watch residents walking through Eastbank in Godot](art/lane-walk.mp4)

## Following a resident

Press **C**, choose a resident and select **Follow resident**. Their current destination and reason appear below the map. Escape or middle-drag releases the camera.

Eastbank workers check outstanding orders and their family commitments. They compare travel costs for available sites, accounting for apprentices and shopping. Growers, woodcutters and masons can work on the outer trail. Weavers can use an extended home. Production and wages settle after a shift on site. One adult per home visits the exchange, with deliveries at closing for anyone missed. Residents can visit relatives, spend time on the greens or tend young children. Routes account for trips already on the streets when each journey starts. Decisions, orders and journeys in progress persist in saves.

## Eastbank homes

Twelve house designs follow their plot’s lane and keep the same style through inheritance and renovation. Check a resident’s home, occupancy and next upgrade in the census (**C**). Older saves retain existing wings.

| Upgrade | Residents needed | Copper | Timber | Stone | Room for family growth |
|---|---:|---:|---:|---:|---:|
| Garden wing | 6 | 36 | 5 | 3 | 10 |
| Upper storey | 7 | 64 | 8 | 5 | 13 |
| Gallery house | 8 | 96 | 10 | 8 | 16 |

Owners must live on the property, keep 54 copper in reserve and wait a week between renovations.

![A thatched home on an Eastbank lane](art/eastbank-homes.jpg)

## Learning a trade

Press **C** and open the **Apprentice register**. Teenagers aged 13–17 seek a workshop that fits local demand and their aptitude. Nearby mentors and parents get a small preference. Each experienced worker can teach one apprentice. On a productive shift the mentor shares one copper with the teenager. Three shifts in one trade qualify the apprentice to produce one extra unit per working day if they practise that trade as an adult. At 18 they choose their own profession. Lessons and previous mentors stay in their census records.

## The Eastbank ward meeting

Press **P** to see how many people missed supper at the last market, check the six trades’ stocks and hear first-home applications. The common bakehouse costs 96 copper, six timber and four stone. Workers with savings pledge money after missed meals. You can cover the balance or let residents finish funding it. At market close the oven uses one grain per meal for people who could not buy bread.

Every seven days the crown can award one 18-copper first-home grant. An applicant must have enough personal savings and an available plot to complete the purchase immediately with that help. Applicants from more crowded homes take priority. Crowded households can also fund a visible side wing with 36 copper, five timber and three stone, increasing capacity from seven to ten.

## The Manor Roll

Press **R** from the lane or governance view to open the manor roll. Time stops while you read. Close it to return to governing, or press Tab afterward to keep walking.

* **Council.** Seven hearings open over the first thirteen days of the new roll. Each presents two rulings with visible costs and consequences. The fair charter, cart axle, cider press and winter hive shelter change household earnings. Popularity of 65 or more earns the common stores a seasonal contribution.
* **Families.** Read about the Alders, Reeds, Mosses and Vales, see their relationships, and check who holds each new deed.
* **Deeds.** The old orchard produces apples and the apiary produces honey. Their crops and earnings change with the season. On the first change of season, Oren inherits Hugh’s orchard and savings. On the second, Lysa’s heirless apiary goes up for sale. A household that can afford 60 copper purchases it, and the treasury collects 6 copper once. The sale waits if nobody can afford it.
* **Chronicle.** The roll records rulings, transfers, fair receipts and seasonal gifts. Seasons last seven simulation days. In an existing save the roll starts on the day the update is first loaded.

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

## Organic Eastbank layout patch
- Keeps 78 stable deed IDs and the same simulation/save structure. Existing Eastbank buildings are repositioned when loading; the original hamlet is unchanged.
- Replaces the rectangular road grid with an irregular spine, eight differently sized branching lanes, dispersed workshops and a bridge/market link.
- Initial households occupy four central lanes. Further residential lanes and individual gardens appear as plots develop; land selection uses the new physical coordinates.
- House facing, scale, garden detail, annex orientation, walking routes and walking collision checks use the new layout.
- This patch uses a fixed authored road/plot topology, not unbounded procedural generation.
