extends GutTest

## Guard for the card-effect statelessness rule (CardEffect: loaded Resources are
## shared, so an effect must keep nothing between calls; vetting rule V21).


# Requirement: no card effect script declares a variable; constants only.
func test_card_effect_scripts_declare_no_variables() -> void:
	# Given every *_effect.gd file under res://data/artists/
	# When each is scanned (comments and text in quotes left out)
	# Then none declares a var at class level, exported or not
	# And each finding names the file and line
	# And the scan found at least one effect script per Artist
	fail_test("not implemented: step 2.1")


# Requirement: no card effect class has a script variable anywhere in its class
# chain, inherited ones included.
func test_card_effect_classes_have_no_script_variables() -> void:
	# Given every behaviour on every card of the loaded catalog
	# When its property list is read
	# Then no property is a script variable (PROPERTY_USAGE_SCRIPT_VARIABLE)
	# And the number of behaviours checked equals the number of *_effect.gd files
	fail_test("not implemented: step 2.1")
