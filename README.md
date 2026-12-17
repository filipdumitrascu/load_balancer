# load_balancer

A key-value load balancer in C based on **consistent hashing**. Servers and keys are placed
on a sorted hash ring, and each key is stored on the first server clockwise from its hash.
When a server joins or leaves, only the keys in its arc of the ring are moved, not the whole dataset.

This is a single-process simulation of the distribution logic (no networking): each "server"
is an in-memory hash table.

## How it works

- **Hash ring:** a sorted array of server labels. Each key goes to the first label with a
  greater hash, wrapping around to the first server at the end of the ring.
- **Virtual nodes:** every server is added **3 times** (labels `id`, `id + 100000`, `id + 200000`)
  so that keys spread more evenly across servers.
- **Adding a server:** it takes over only the keys from the next server on the ring whose hash falls before it.
- **Removing a server:** its keys move to the next different server on the ring.
- **Storage:** each server is a hash table with 100 buckets and separate chaining.
- **Hash functions:** djb2 for string keys and an integer mixing hash for server labels.

## Build and run

```bash
make build
./load_balancer input.txt
```

## Commands

| Command | Effect |
|---|---|
| `add_server <id>` | add a server (with its 3 virtual nodes) and rebalance the affected keys |
| `remove_server <id>` | remove a server and move its keys to the next server on the ring |
| `store "<key>" "<value>"` | store a key-value pair |
| `retrieve "<key>"` | print the value and the server that holds it |

## Example

Input:
```
add_server 0
add_server 1
store "apple" "red"
store "banana" "yellow"
store "grape" "purple"
store "kiwi" "green"
add_server 2
retrieve "apple"
retrieve "banana"
remove_server 0
retrieve "grape"
retrieve "kiwi"
retrieve "mango"
```

Output:
```
Stored red on server 0.
Stored yellow on server 0.
Stored purple on server 0.
Stored green on server 1.
Retrieved red from server 0.
Retrieved yellow from server 0.
Retrieved purple from server 1.
Retrieved green from server 2.
Key mango not present.
```

Adding server 2 moved only `kiwi` (from server 1 to server 2), and removing server 0 moved only
its own keys: `grape` went to server 1.


## Possible improvements

- Finding the server for a key scans the ring linearly; a binary search would make lookups O(log n).
- More virtual nodes per server would give a more even key distribution.
