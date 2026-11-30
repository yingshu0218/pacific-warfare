extends "res://tests/fixtures/combat_test.gd"

func run_test() -> void:
	expect(ConfigurationLabel.format_year("1945-04-06") == "配置年份：1945 年", "Latest fit date is shown as a year")
	expect(ConfigurationLabel.format_year("1944-04") == "配置年份：1944 年", "An unchanged earlier fit remains 1944")
	expect(ConfigurationLabel.format_year("1944–1945 subtype; no individual airframe fixed") == "配置年份：1944 至 1945 年", "Uncertain fit years remain a range")
	expect(ConfigurationLabel.format_year("1944–45 · P-51D") == "配置年份：1944 至 1945 年", "Compact date spans do not drop the second year")
	expect(ConfigurationLabel.format_year("") == "配置年份：待核", "Unknown year is not guessed")
	expect(ConfigurationLabel.format_year("19450") == "配置年份：待核", "Malformed year is not truncated")
	var session: FirstPlayableSession = FirstPlayableSession.new()
	var errors: PackedStringArray = session.load_battle()
	expect(errors.is_empty(), "The normal fictional battle loads without any configuration-year restriction")
	if errors.is_empty():
		var hud: ObserverHud = ObserverHud.new()
		root.add_child(hud)
		hud.reset_hud(session)
		expect(hud.unit_detail.text.contains("配置年份：1944 年"), "The existing Yamato panel reads the loaded fit, not the target fit")
		var observed: Dictionary = {}
		for index: int in range(hud.selector.item_count):
			var id: String = str(hud.selector.get_item_metadata(index))
			hud.selector.select(index)
			hud.selector.item_selected.emit(index)
			hud.refresh(session, "", "")
			var definition: UnitDefinition = session.catalog.unit(session.units[id].definition_id)
			var label: String = ConfigurationLabel.format_year(definition.configuration_date)
			observed[label] = true
			expect(hud.unit_detail.text.contains(label), "Selecting %s shows its own configuration year" % id)
		expect(observed.size() > 1, "Different years coexist in the same fictional battle")
		hud.free()
	finish("configuration year labels")
