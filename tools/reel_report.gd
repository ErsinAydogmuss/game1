extends SceneTree
## Çekişme denge raporu: her balık, boy (yıldız kümesi), bot tarzı ve mod için yakalama, kopma, kaçma
## oranları ve süreler. Sayılar data/fish.json, data/rules.json ve data/gear.json'dan gelir.
##   godot --headless --path . -s res://tools/reel_report.gd
##   godot --headless --path . -s res://tools/reel_report.gd -- --gear=mid   (cam elyafı kamış + naylon misina)
##   godot --headless --path . -s res://tools/reel_report.gd -- --gear=top   (en iyi şamandıra takımı)
##   godot --headless --path . -s res://tools/reel_report.gd -- --technique=bottom [--gear=mid|top]
##   godot --headless --path . -s res://tools/reel_report.gd -- --fish=keeper [--gear=mid|top]
## --technique= (spin, bottom, fly, ice): o teknikle gelen türler (fish.json affinity; şamandırada bütün
## türler, karşılaştırma için), tekniğin kamışı
## (start: ilk kamışı, mid: ikincisi + naylon misina, top: tekniğin en iyi takımı) ve balığın
## takıldığı uzaklık oyundan ölçülen aralıkta (data/sim.json techniques.<teknik>.start_m; dipte
## uzakta takılır, çekişme uzun sürer). Çekişme her teknikte aynı kurallarla (alabalığın ilk çırpınması
## fight.first_burst, sıçrayışı yalnızca görünüş). Buzda (Buz Gölü'nün türleri) çekişme dikey: uzaklık yemin
## derinliği, balık derinlik + escape_m'yi geçerse kaçar (rules.json techniques.ice).
## --fish= yalnızca o tür (virgülle birkaç). Hikâyenin balığı (Gölün Bekçisi; bölgelerin tablosunda yok) yalnızca
## böyle bakılır: tekniği dip, takıldığı uzaklık takımın menzili (kurşun menzilin sonuna düşer), dalışları
## (fight.stages) ayrı sütunda.
## Hedefler (docs/gdd.md §5): iyi oyuncu (kusursuz, 0,4 sn) takımın taşıdığı her balığı tutar;
## Kızılkanat 4–7 sn, Yayın 14–20 sn; hep basılı tutan koparır. İri türün
## taşımayı aşan (fazla iri) 4–5★'ını iyi oyuncu tutamaz, kusursuz pompalayan da çoğunlukla kaçırır.

const RUNS := 200
## Başlangıç uzaklıkları (m): atışların çoğu bu aralıkta.
const DISTANCES := [4.0, 5.0, 6.0, 7.0, 8.0, 9.0]
## Boy kümeleri: [ad, en az yüzdelik, en çok yüzdelik (ppm, hariç)]. 1–3★ her türde; 4★ ve 5★
## yalnızca iri türde ayrı satır (öteki türde boy çekişmeyi değiştirmez).
const GROUPS := [["1-3★", 0, 700000], ["4★", 700000, 900000], ["5★", 900000, 1000000]]


func _initialize() -> void:
	var db := ContentDB.load_default()
	for e in db.errors:
		printerr("İçerik hatası: " + e)
	var mode := "start"
	var technique := "float"
	var only := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--gear="):
			mode = arg.get_slice("=", 1)
		elif arg.begins_with("--technique="):
			technique = arg.get_slice("=", 1)
		elif arg.begins_with("--fish="):
			only = arg.get_slice("=", 1).split(",", false)
	for id in only:
		if db.fish_by_id(id).is_empty():
			printerr("Bilinmeyen balık: " + id)
			quit(1)
			return
		# Hikâyenin balığı dipte gelir (altın hamur) ve kendi uzaklığında takılır: tek başına ölçülür. Bölge canavarı
		# (yapı 5) bölgesinin etkili tekniğiyle ve istediği takımla, tekniğin uzaklıklarında.
		if bool(db.fish_by_id(id)["story"]):
			if only.size() > 1:
				printerr("Hikâyenin balığı ve canavar tek başına ölçülür: --fish=" + id)
				quit(1)
				return
			technique = "bottom" if not Bosses.is_boss(id) else Bosses.technique_of(db, Bosses.spot_of(db, id), id)
	if not db.has_technique(technique):
		printerr("Bilinmeyen teknik: " + technique)
		quit(1)
		return
	if not mode in ["start", "mid", "top"]:
		printerr("Bilinmeyen takım: %s (--gear=mid ya da --gear=top; verilmezse başlangıç takımı)" % mode)
		quit(1)
		return
	var gear := gear_for(db, mode, technique)
	var distances := distances_for(technique)
	if only.size() == 1 and Bosses.is_boss(only[0]):
		gear = boss_gear(db, only[0])
		if technique == ContentDB.ICE:
			distances = ice_dive_distances(db)
	elif only.size() == 1 and bool(db.fish_by_id(only[0])["story"]):
		distances = story_distances(gear)
	var max_distance: float = gear.range_m + db.rules.escape_extra + gear.escape_extra
	# Buz: kaçma sınırı her denemede takılma uzaklığı + pay (FishingSession: tekniğin escape_margin'i).
	var vertical_margin := -1.0
	if technique == ContentDB.ICE:
		vertical_margin = IceTechnique.new(db.rules).escape_m + gear.escape_extra
		max_distance = distances[-1] + vertical_margin
	var bots := [
		["kusursuz", ReelBot.Style.PERFECT, 0.0],
		["tepki 0,4", ReelBot.Style.REACT, 0.4],
		["tepki 0,7", ReelBot.Style.REACT, 0.7],
		["hep basılı", ReelBot.Style.ALWAYS, 0.0],
		["pompa", ReelBot.Style.PUMP, 0.0],
	]
	var rod_name := str(gear.items.get("rod", ""))
	print("Çekişme raporu: %s (%d deneme, başlangıç %.1f–%.1f m, boy kümenin içinde eşit aralıklı; takım: %s, %s, taşıma %d★, kaçma %.1f m)" % [
			technique, RUNS, distances[0], distances[-1], {"start": "başlangıç", "mid": "ikinci kamış + naylon misina",
			"top": "en iyi"}.get(mode, mode), rod_name, gear.carry, max_distance])
	print("")
	print("%-12s %-5s %-11s %7s %7s %7s %7s %8s %8s %8s %6s" % ["balık", "boy", "bot", "tutar", "koparır", "kaçar",
			"bitmedi", "ort sn", "en çok", "kırmızı", "dalış"])
	for f in db.fish:
		if not _wanted(db, str(f["id"]), technique, only):
			continue
		var fight: Dictionary = f["fight"]
		for g: Array in GROUPS:
			if int(g[1]) > 0 and not bool(fight["heavy"]):
				continue
			var heavy_mark := "*" if ReelModel.excess_for(fight, int(g[1]), gear.carry) > 0 else ""
			for b: Array in bots:
				var caught := 0
				var snapped := 0
				var escaped := 0
				var total_s := 0.0
				var max_s := 0.0
				var red := 0.0
				var dives := 0
				for i in RUNS:
					var start: float = distances[i % distances.size()]
					var cap := start + vertical_margin if vertical_margin >= 0.0 else max_distance
					var model := ReelModel.new(db.rules, fight, gear.reel_speed, start, cap, false,
							Dice.derive(4242, i), gear, percentile_in(g, i, RUNS))
					var result := ReelBot.play(model, ReelBot.make(b[1], b[2]))
					dives += int(result.get("dives", 0))
					match int(result["outcome"]):
						ReelModel.Outcome.CAUGHT:
							caught += 1
							total_s += float(result["seconds"])
							max_s = maxf(max_s, float(result["seconds"]))
						ReelModel.Outcome.SNAPPED:
							snapped += 1
						ReelModel.Outcome.ESCAPED:
							escaped += 1
					red += float(result["red"])
				var unfinished := RUNS - caught - snapped - escaped
				print("%-12s %-5s %-11s %6.0f%% %6.0f%% %6.0f%% %6.0f%% %8.1f %8.1f %8.2f %6.2f" % [f["id"],
						str(g[0]) + heavy_mark, b[0], 100.0 * caught / RUNS, 100.0 * snapped / RUNS, 100.0 * escaped / RUNS,
						100.0 * unfinished / RUNS, total_s / maxi(1, caught), max_s, red / RUNS, float(dives) / RUNS])
	print("")
	print("* fazla iri: iri türün yıldızı takımın taşımasını aşıyor. bitmedi: %d sn'de sonuçlanmadı (pompalayan" % roundi(float(ReelBot.LIMIT_STEPS) / FishingRules.HZ))
	print("  fazla iri balığı yerinde tutabilir ama getiremez; bırakınca kaçar). dalış: çekişme başına (Bekçi).")
	print("")
	# Süreler orta uzaklıkta (şamandırada eskisi gibi 6 m).
	var middle: float = 6.0 if technique == "float" else (distances[0] + distances[-1]) * 0.5
	print("Süreler (%.1f m, kusursuz, 1–3★): " % middle)
	for f in db.fish:
		if not _wanted(db, str(f["id"]), technique, only):
			continue
		var times: Array[float] = []
		for i in RUNS:
			var cap := middle + vertical_margin if vertical_margin >= 0.0 else max_distance
			var model := ReelModel.new(db.rules, f["fight"], gear.reel_speed, middle, cap,
					false, Dice.derive(777, i), gear, percentile_in(GROUPS[0], i, RUNS))
			var result := ReelBot.play(model, ReelBot.make(ReelBot.Style.PERFECT))
			times.append(float(result["seconds"]))
		times.sort()
		print("  %-12s en az %.1f  ortanca %.1f  en çok %.1f sn" % [f["id"], times[0], times[times.size() >> 1], times[-1]])
	quit()


## Bölge canavarının istediği takım (fish.json fight.gear) başlangıç takımının üstüne (yapı 5).
static func boss_gear(db: ContentDB, boss_id: String) -> GearStats:
	var items := db.gear_start.duplicate()
	for gid: String in (db.fish_by_id(boss_id)["fight"]["gear"] as PackedStringArray):
		items[str(db.gear_item(gid)["category"])] = gid
	var none: Array[String] = []
	return GearStats.from_items(db, items, none)


## Raporda yer alan tür: --fish= verildiyse yalnızca onlar; yoksa _reported (hikâyenin balığı hiç).
static func _wanted(db: ContentDB, fish_id: String, technique: String, only: PackedStringArray) -> bool:
	if not only.is_empty():
		return fish_id in only
	return not bool(db.fish_by_id(fish_id)["story"]) and _reported(db, fish_id, technique)


## Raporda yer alan tür: şamandırada hepsi (çekişme modelinin karşılaştırması; docs/gdd.md §5
## tabloları), öteki teknikte yalnızca göllerde (Buz Gölü dahil) o teknikle gelenler (sinek yalnızca dere ağzında:
## yatkınlığı olan ama orada yaşamayan tür sinekle hiç gelmez). Yalnızca belli vakitte gelen tür (Ay
## Turnası, Kocabaş) kendi vaktinde bakılır.
static func _reported(db: ContentDB, fish_id: String, technique: String) -> bool:
	if technique == "float":
		return true
	var ctx := CatchOdds.own_conditions(db, fish_id)
	ctx["technique"] = technique
	for spot in db.spots:
		for z in db.zones_of(str(spot["id"])):
			if CatchOdds.species_ppm(db, z, ctx).has(fish_id):
				return true
	return false


## Rapor ve testlerin takımları: start (tekniğin ilk kamışı; şamandırada bambu olta), mid (başlangıç +
## tekniğin ikinci kamışı (şamandırada cam elyafı) ve naylon misina: 4★ taşır), top (tekniğin en iyi
## takımı).
static func gear_for(db: ContentDB, mode: String, technique: String = "float") -> GearStats:
	var rods := db.rods_of(technique)
	var none: Array[String] = []
	var items := db.gear_start.duplicate()
	match mode:
		"top":
			return GearStats.best(db, technique)
		"mid":
			items["rod"] = str(rods[mini(1, rods.size() - 1)]["id"])
			items["line"] = "line_mono"
			return GearStats.from_items(db, items, none)
	if technique == "float":
		return GearStats.starter(db)
	items["rod"] = str(rods[0]["id"])
	return GearStats.from_items(db, items, none)


## Balığın takıldığı uzaklıklar (m): şamandırada DISTANCES; öteki teknikte oyundan ölçülen aralıkta
## (data/sim.json techniques.<teknik>.start_m) DISTANCES kadar eşit aralıklı.
static func distances_for(technique: String) -> Array[float]:
	var out: Array[float] = []
	if technique == "float":
		for d: float in DISTANCES:
			out.append(d)
		return out
	var timing := SessionSim.load_timing()
	var own: Dictionary = (timing.get("techniques", {}) as Dictionary).get(technique, {})
	var span: Variant = own.get("start_m", timing.get("start_m", [4.0, 9.0]))
	var lo := float((span as Array)[0])
	var hi := float((span as Array)[1])
	for i in DISTANCES.size():
		out.append(lerpf(lo, hi, float(i) / (DISTANCES.size() - 1)))
	return out


## Hikâyenin balığının takıldığı uzaklıklar (m): kurşun menzilin sonuna düşer (derin ortada su menzilden geniş);
## menzil ile 2 m kısası arasında DISTANCES kadar eşit aralıklı.
static func story_distances(gear: GearStats) -> Array[float]:
	var out: Array[float] = []
	for i in DISTANCES.size():
		out.append(gear.range_m - 2.0 * float(i) / (DISTANCES.size() - 1))
	return out


## Buzda dalışlı balığın (Ak Sakal) takıldığı uzaklıklar (m): dibe dalar (IceTechnique.fight_distance): dive_min_m ile
## en derin deliğin dibi (gölün en derini − bottom_gap_m) arasında DISTANCES kadar eşit aralıklı.
static func ice_dive_distances(db: ContentDB) -> Array[float]:
	var ice := IceTechnique.new(db.rules)
	var hi := maxf(ice.dive_min_m, db.lake(IceLake.ID).max_depth - ice.bottom_gap_m)
	var out: Array[float] = []
	for i in DISTANCES.size():
		out.append(lerpf(ice.dive_min_m, hi, float(i) / (DISTANCES.size() - 1)))
	return out


## Kümenin i. denemesinin boy yüzdeliği: kümenin içinde eşit aralıklı.
static func percentile_in(group: Array, i: int, runs: int) -> int:
	var low := int(group[1])
	var high := int(group[2])
	return low + int(float(high - low) * (float(i) + 0.5) / runs)
