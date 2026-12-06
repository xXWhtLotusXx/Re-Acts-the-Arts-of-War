@abstract
class_name PlayerControllerFactory
extends RefCounted

## Makes the controller for a seat when a match starts or a phone rejoins.

## The controller for a seat played from the phone at the end of `connection`.
@abstract func phone_controller(connection: PlayerConnection) -> PlayerController
