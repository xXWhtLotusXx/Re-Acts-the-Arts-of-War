@abstract
class_name PlayerConnection
extends RefCounted

## A two-way message pipe between the table and one phone. The same interface
## on both ends; the table and phone code never learn whether it runs over the
## Wi-Fi (LocalNetworkConnection) or, later, over the internet (vetting rule
## V23).

## Sends a message, queued until the pipe is open.
@abstract func send(message: ProtocolMessage) -> void

## Moves bytes along; call once a frame with the milliseconds since the last
## call (from the composition root's _process), so connection code needs no
## clock and tests can move time on. Nothing arrives or leaves without it.
@abstract func poll(elapsed_milliseconds: int) -> void

## Every message received since the last call, in order. Bytes that don't
## decode to a message close the connection (only broken or hostile senders
## send them).
@abstract func take_messages() -> Array[ProtocolMessage]

## Whether the pipe is connected now (not still connecting, not closed or lost).
@abstract func is_open() -> bool

## Whether the pipe is finished for good: closed, lost, or never connected.
@abstract func is_closed() -> bool

@abstract func close() -> void

## Which device is at the other end, as an opaque key that stays the same
## across that device's connections (on the Wi-Fi, its address), so the table
## can hold a device to account (wrong passwords) without knowing what the key
## means. "" when unknown. On the local Wi-Fi every phone has its own
## address; behind a shared address (a NAT, as internet play may meet) several
## phones would share a key, so an internet connection must supply a better one.
@abstract func sender_key() -> String
