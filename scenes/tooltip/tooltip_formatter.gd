extends RefCounted
class_name Tooltip_Formatter

const C_TITLE := "#000000"
const C_LABEL := "#a0a0a0"
const C_PASSIVE := "#7CFF7C"
const C_DECK := "#66CCFF"
const C_WARN := "#FF9A9A"
const C_ACCENT := "#FFD27D"

const C_MAT_WOOD := "#C49A6C"
const C_MAT_PLASTIC := "#66CCFF"
const C_MAT_STEEL := "#C0C0C0"
const C_MAT_PAPER := "#D96868"



# public api ------------------------------------------------------------

static func format_tile(inst: Tile_Instance, _run: Run_State = null) -> String:
	if inst == null or inst.tile_data == null:
		return _title_inline("Unknown tile")

	var lines: Array[String] = []
	lines.append(_title_inline(inst.get_text()))
	lines.append("score: [b]%d[/b]" % inst.tile_data.base_score)

	var mat_line := _material_line(inst)
	if mat_line != "":
		lines.append(mat_line)
	
	return "\n".join(lines)


static func format_passive(rule: Passive_Rule) -> String:
	if rule == null:
		return _title("????")

	var name := rule.display_name if rule.display_name != "" else rule.id
	var out := ""
	out += _title(name)

	if rule.description != "":
		out += "\n" + _paragraph(_highlight_keywords(_escape_bbcode(rule.description)))

	# trigger line
	out += "\n" + _line("[color=%s]triggers %s[/color]" % [C_LABEL, _hook_to_human(rule.hook)])
	
	# rarity line
	#out += "\n" + _line("rarity: %s" % _rarity_to_human(rule.rarity))

	return out.strip_edges()


static func format_upgrade(upgrade: Upgrade_Data) -> String:
	if upgrade == null:
		return _title("????")

	var out := ""
	out += _title(upgrade.title)

	if upgrade.description != "":
		out += "\n" + _paragraph(_highlight_keywords(_escape_bbcode(upgrade.description)))
	
	# out += "\n" + _line("rarity: %s" % _rarity_to_human(upgrade.rarity))

	return out.strip_edges()



# formatting helpers ------------------------------------------------------------

static func _title(text: String) -> String:
	return "[center][b][color=%s]%s[/color][/b][/center]\n" % [C_TITLE, _escape_bbcode(text)]

static func _section(text: String, center: bool = false) -> String:
	if center:
		return "[center][color=%s]%s[/color][/center]\n" % [C_LABEL, _escape_bbcode(text)]
	return "[color=%s]%s[/color]\n" % [C_LABEL, _escape_bbcode(text)]

static func _line(text: String) -> String:
	return "%s\n" % text

static func _bullet(text: String) -> String:
	return "• %s\n" % text

static func _paragraph(text: String) -> String:
	return "%s\n" % text



# tile helpers ------------------------------------------------------------

static func _material_line(inst: Tile_Instance) -> String:
	if inst == null:
		return ""
		
	if inst.has_tag("wooden"):
		return "[color=%s]wooden[/color] — x1.75 score" % C_MAT_WOOD

	if inst.has_tag("plastic"):
		return "[color=%s]plastic[/color] — x1.25 in hand" % C_MAT_PLASTIC

	if inst.has_tag("steel"):
		return "[color=%s]steel[/color] — retriggers tile twice" % C_MAT_STEEL

	if inst.has_tag("paper"):
		return "[color=%s]paper[/color] — +14 score" % C_MAT_PAPER

	return ""



# passive helpers ------------------------------------------------------------

static func _hook_to_human(h: int) -> String:
	match h:
		Passive_Rule.Hook.BEFORE_WORD:
			return "before word"
		Passive_Rule.Hook.AFTER_TILE:
			return "after tile"
		Passive_Rule.Hook.AFTER_SLOT:
			return "after slot"
		Passive_Rule.Hook.AFTER_WORD:
			return "after word"
		_:
			return "????"
			

static func _rarity_to_human(r: int) -> String:
	match r:
		Upgrade_Data.Rarity.COMMON: return "Common"
		Upgrade_Data.Rarity.UNCOMMON: return "Uncommon"
		Upgrade_Data.Rarity.RARE: return "Rare"
		_: return "Unknown"



# text helpers ------------------------------------------------------------

static func _escape_bbcode(s: String) -> String:
	return s.replace("[", "\\[").replace("]", "\\]")


static func _title_inline(text: String) -> String:
	return "[center][b][color=%s]%s[/color][/b][/center]" % [C_TITLE, _escape_bbcode(text)]
	

static func _highlight_keywords(s: String) -> String:
	var out := s
	out = out.replace("wooden", "[color=%s][b]wooden[/b][/color]" % C_MAT_WOOD)
	out = out.replace("plastic", "[color=%s][b]plastic[/b][/color]" % C_MAT_PLASTIC)
	out = out.replace("steel", "[color=%s][b]steel[/b][/color]" % C_MAT_STEEL)
	out = out.replace("paper", "[color=%s][b]paper[/b][/color]" % C_MAT_PAPER)
	return out
