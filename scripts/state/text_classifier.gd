extends Object
class_name Text_Classifier

const BASE_VOWELS := {
	"A": true,
	"E": true,
	"I": true,
	"O": true,
	"U": true,
	"Y": true,
}


static func alpha_count(text: String) -> int:
	var count := 0
	var upper := text.to_upper()
	for i in range(upper.length()):
		var ch := upper.substr(i, 1)
		if ch >= "A" and ch <= "Z":
			count += 1
	return count


static func count_base_vowels(text: String) -> int:
	var count := 0
	var upper := text.to_upper()
	for i in range(upper.length()):
		var ch := upper.substr(i, 1)
		if BASE_VOWELS.has(ch):
			count += 1
	return count


static func count_base_consonants(text: String) -> int:
	var count := 0
	var upper := text.to_upper()
	for i in range(upper.length()):
		var ch := upper.substr(i, 1)
		if ch >= "A" and ch <= "Z" and not BASE_VOWELS.has(ch):
			count += 1
	return count


static func has_base_vowel(text: String) -> bool:
	return count_base_vowels(text) > 0


static func has_base_consonant(text: String) -> bool:
	return count_base_consonants(text) > 0
