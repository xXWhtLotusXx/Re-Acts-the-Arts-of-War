extends GutTest

# Requirement: Godot 4.7.2 enforces `@abstract`. A class that extends an
# abstract class without implementing every abstract method must not compile.
# The whole design depends on this: every interface is an abstract class, and
# only concrete classes implementing all of its methods may be created.
#
# The faulty class is compiled from a string at runtime, never saved as a
# test file, so the expected parse error can't hide a real test from the runner.
const SOURCE_THAT_SKIPS_AN_ABSTRACT_METHOD: String = """
@abstract
class Interface:
	@abstract func required_behaviour() -> int

class ImplementationThatForgets extends Interface:
	pass
"""

const SOURCE_THAT_IMPLEMENTS_EVERY_ABSTRACT_METHOD: String = """
@abstract
class Interface:
	@abstract func required_behaviour() -> int

class ImplementationThatComplies extends Interface:
	func required_behaviour() -> int:
		return 1
"""


func test_missing_abstract_method_fails_to_compile() -> void:
	# Given a class extending an abstract class but missing its abstract method
	var script_under_test: GDScript = GDScript.new()
	script_under_test.source_code = SOURCE_THAT_SKIPS_AN_ABSTRACT_METHOD
	# When Godot compiles it
	var compile_result: Error = script_under_test.reload()
	# Then compilation fails with a parse error
	assert_eq(compile_result, ERR_PARSE_ERROR,
			"A class that skips an abstract method must not compile.")
	# And the error names the missing abstract method (this also marks the
	# expected error as handled, so the runner does not count it as unexpected)
	assert_engine_error("must implement \"Interface.required_behaviour()\"",
			"Godot must report the missing abstract method.")


func test_complete_implementation_compiles() -> void:
	# Given a class that implements every abstract method
	var script_under_test: GDScript = GDScript.new()
	script_under_test.source_code = SOURCE_THAT_IMPLEMENTS_EVERY_ABSTRACT_METHOD
	# When Godot compiles it
	var compile_result: Error = script_under_test.reload()
	# Then it compiles cleanly, so a parse error elsewhere means a missing
	# abstract method, not a broken compile step
	assert_eq(compile_result, OK,
			"A class implementing every abstract method must compile.")
