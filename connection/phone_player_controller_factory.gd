class_name PhonePlayerControllerFactory
extends PlayerControllerFactory

## Makes PhonePlayerControllers. (A factory creating its products is the
## composition-root rule's allowed exception: this factory is itself built in a
## composition root.)


func phone_controller(connection: PlayerConnection) -> PlayerController:
	# Plain-English implementation:
	# 1. Return a new PhonePlayerController over the connection.
	assert(false, "not implemented: step 3.2")
	return null
