CFLAGS=-Wall -Wextra -std=c99

build:
	gcc $(CFLAGS) *.c -o load_balancer 

clean:
	rm -rf load_balancer

.PHONY: pack clean