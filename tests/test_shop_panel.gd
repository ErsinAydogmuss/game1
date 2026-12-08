extends BaseTest
## Dükkân paneli: her teknikte her sekmede en çok 6 kart (kaydırma yok, parmakla aranmaz; Ekstra'da Destekçi
## Paketi'nin kartı da) ve
## satılan her takım bir teknikte bir sekmede (Kamış ve tekniğe özel sekme bakılan tekniğin;
## ötekiler her teknikte aynı). Kovalar tek kartta: sırası gelen (sahip olunanın bir üstü).


## Dükkânda bakılabilen teknikler (kamışı olanlar).
func _techniques() -> Array[String]:
	var out: Array[String] = []
	for id in ContentDB.TECHNIQUES:
		if content().has_technique(id):
			out.append(id)
	return out


func test_every_tab_fits_one_page() -> void:
	for look in _techniques():
		for t: Array in ShopPanel.TABS:
			var items := ShopPanel.items_for(content(), str(t[0]), null, look)
			# Ekstra sekmesinin sonunda Destekçi Paketi'nin kartı (ShopPanel.SUPPORTER_TAB).
			var cards := items.size() + (1 if str(t[0]) == ShopPanel.SUPPORTER_TAB else 0)
			assert_true(cards <= ShopPanel.CARDS, "%s: %s sekmesinde %d kart (en çok %d)" % [look, t[0],
					cards, ShopPanel.CARDS])


func test_every_gear_item_has_a_tab() -> void:
	var shown := {}
	for look in _techniques():
		var here := {}
		for t: Array in ShopPanel.TABS:
			for g in ShopPanel.items_for(content(), str(t[0]), null, look):
				assert_true(not here.has(str(g["id"])), "%s: iki sekmede birden: %s" % [look, g["id"]])
				here[str(g["id"])] = true
				shown[str(g["id"])] = true
	for g in content().gear:
		# Kovalar ve tuzaklar sırası gelince (aşağıda; test_trap_sim).
		if str(g["category"]) in ["bucket", "trap"]:
			continue
		assert_true(shown.has(str(g["id"])), "dükkânda yok: " + str(g["id"]))
	assert_true(shown.has("trap_1"), "Ekstra sekmesinde ilk tuzak")


## Ekstra sekmesinde kovalardan yalnızca sıradaki: alındıkça bir üstü gelir; hepsi alınınca en büyüğü.
func test_buckets_show_one_at_a_time() -> void:
	var db := content()
	var save := SaveData.create_new(0)
	var seen: Array[String] = []
	for i in 10:
		var buckets: Array[String] = []
		for g in ShopPanel.items_for(db, "extra", save):
			if str(g["category"]) == "bucket":
				buckets.append(str(g["id"]))
		assert_eq(buckets.size(), 1, "tek kova kartı")
		if buckets.is_empty() or buckets[0] in seen:
			break
		seen.append(buckets[0])
		save.owned.append(buckets[0])
	var paid := 0
	for g in db.gear_in("bucket"):
		if int(g["price"]) > 0:
			paid += 1
	assert_eq(seen.size(), paid, "satılık her kova sırayla gelir: %s" % str(seen))
	var last := Bucket.next_bucket(db, save)
	assert_eq(int(last["capacity"]), Bucket.capacity(db, save), "hepsi alınınca en büyüğü (sende)")
	var extra := ShopPanel.items_for(db, "extra", SaveData.create_new(0))
	var ids: Array[String] = []
	for g in extra:
		ids.append(str(g["id"]))
	assert_true("net" in ids and "boat" in ids, "Ekstra: kepçe ve sandal (%s)" % str(ids))


func test_stats_exist_on_items() -> void:
	for category: String in ShopPanel.STATS:
		for g in content().gear_in(category):
			for stat: Array in ShopPanel.STATS[category]:
				assert_true(g.has(str(stat[0])), "%s: değer yok: %s" % [g["id"], stat[0]])


## Sekme adları (her teknikte, iki dilde) sekmeye sığar: uzun ad (Yapay yem) küçülür, en küçük boyda
## da sekme görselinin payları içinde kalır.
func test_tab_titles_fit() -> void:
	var rows := {}
	var f := FileAccess.open("res://localization/strings.csv", FileAccess.READ)
	while f != null and not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() >= 3:
			rows[row[0]] = row
	var keys: Array[String] = []
	for t: Array in ShopPanel.TABS:
		keys.append(str(t[2]))
	for look: String in ShopPanel.TECHNIQUE_TACKLE:
		keys.append(str((ShopPanel.TECHNIQUE_TACKLE[look] as Array)[1]))
	var font := UiKit.display_font()
	var room := ShopPanel.tab_text_room()
	assert_true(room > 100.0, "sekmede yazıya yer var (%.0f)" % room)
	for key in keys:
		for column: int in [1, 2]:
			var text := UiKit.upper((rows[key] as PackedStringArray)[column])
			var size := UiKit.fit_size(text, font, 26, room, ShopPanel.TAB_MIN_FONT)
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			assert_true(width <= room, "%s (%s) sekmeye sığmıyor: %.0f > %.0f" % [key, "en" if column == 1 else "tr",
					width, room])


## Nine'nin başlıktaki her sözü (sayılı olanlar en geniş sayıyla: en yüksek rütbe, 6 basamaklı satış)
## söz satırının en dar hâlinde iki dilde en çok iki satır: başlık kapat düğmesinin boyunu (122)
## aşmaz, dükkân telefonda küçülmeden sığar ("?" düğmesine yer açmak için satır daraldı).
func test_nine_lines_fit_two_lines() -> void:
	var rows := {}
	var f := FileAccess.open("res://localization/strings.csv", FileAccess.READ)
	while f != null and not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() >= 3:
			rows[row[0]] = row
	var font := UiKit.body_font()
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var line_h := font.get_height(UiKit.SIZE_BODY)
	for key: String in ShopPanel.LINE_KEYS:
		assert_true(rows.has(key), "çeviri yok: " + key)
		if not rows.has(key):
			continue
		for column: int in [1, 2]:
			var text := (rows[key] as PackedStringArray)[column].replace("%d", str(content().max_rank())).replace("%s", "999.999")
			var lines := roundi(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, ShopPanel.LINE_MIN,
					UiKit.SIZE_BODY, -1, flags).y / line_h)
			assert_true(lines <= 2, "%s (%s) %d satır: %s" % [key, "en" if column == 1 else "tr", lines, text])


## Başlık en geniş hâliyle panele sığar: Nine'nin yüzü, en dar söz satırı, bütün teknik düğmeleri,
## 6 basamaklı para, "?" ve kapat düğmesi.
func test_header_fits_with_help_button() -> void:
	var style := UiKit.framed("panel", UiKit.dialog_style(), 64.0)
	var inner := ShopPanel.WIDTH - style.get_margin(SIDE_LEFT) - style.get_margin(SIDE_RIGHT)
	# Başlıkta yalnızca oyuncunun gölünün teknikleri (ShopPanel.lake_techniques): en kalabalık göl.
	var techs := 0
	for spot in content().spots:
		techs = maxi(techs, content().techniques_in(str(spot["id"])).size())
	# Para hapı fontla ölçülür (ağaçta olmayan Control'ün temadan gelen boyları hesaplanmaz):
	# Dialog.coin_pill'in sikkesi (58), arası (10), 52 boyda sayı ve hapın payları.
	var style_pill := UiKit.pill_style()
	var coins := 58.0 + 10.0 + UiKit.display_font().get_string_size(UiKit.format_int(999_999), HORIZONTAL_ALIGNMENT_LEFT,
			-1, 52).x + style_pill.get_margin(SIDE_LEFT) + style_pill.get_margin(SIDE_RIGHT)
	var gap := float(ShopPanel.HEADER_GAP)
	var extra := techs * ShopPanel.TECH_BUTTON.x + (techs - 1) * 8.0 + coins + 122.0 + 2.0 * gap
	var width := ShopPanel.FACE + ShopPanel.LINE_MIN + extra + 122.0 + 4.0 * gap
	assert_true(width <= inner, "başlık sığmıyor: %.0f > %.0f (para hapı %.0f)" % [width, inner, coins])
