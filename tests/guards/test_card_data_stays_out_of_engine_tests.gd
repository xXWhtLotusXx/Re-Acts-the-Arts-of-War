extends GutTest

## Guard for vetting rule V15: engine behaviour is proven without card data.
## Lives outside tests/engine/ because it has to name what it forbids there.


# Requirement: no engine test reaches real card data.
func test_engine_tests_use_no_card_data() -> void:
	# Given every .gd file under res://tests/engine/
	# When each is scanned (comments and text in quotes left out)
	# Then none mentions res://data, ResourceCardCatalog, ResourceLoader, or the
	#   class_name of any script under res://data/
	# And each finding names the file and line
	# And the list of forbidden class names is not empty (so the guard can't
	#   pass by finding nothing to forbid)
	fail_test("not implemented: step 2.1")
