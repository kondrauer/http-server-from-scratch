# HTTP Server From Scratch

A functional HTTP server written entirely in x86-32 assembly, demonstrating low-level socket programming and syscall interactions on Linux. Serves HTTP/1.1 responses without external libraries.

## Features

- **Raw syscalls**: Direct system calls for socket creation, binding, listening, and accepting connections
- **Network byte order handling**: Proper port serialization for network communication
- **HTTP/1.1 compliance**: Serves valid HTTP responses with headers and HTML content
- **Connection loop**: Accepts and handles multiple client connections sequentially

## Requirements

- x86-32 bit Linux system (or 64-bit with 32-bit support)
- `nasm` (Netwide Assembler)
- `ld` (GNU linker with 32-bit support)

## Building

```bash
nasm -f elf -F dwarf -g server.asm
ld -m elf_i386 -o server server.o
```

## Running

```bash
./server
```

The server listens on `0.0.0.0:8080`. Test it with:

```bash
curl http://localhost:8080
```

## Learning Resources

This project references:

- [x86 Assembly Guide](https://flint.cs.yale.edu/cs421/papers/x86-asm/asm.html)
- [x86 Instructions Reference](https://www.felixcloutier.com/x86/)
- [Linux Man Pages](https://manpages.debian.org/)
- [Linux x86 Syscall Table](https://github.com/torvalds/linux/blob/v6.16-rc1/arch/x86/entry/syscalls/syscall_32.tbl)

## Potential Improvements

- [ ] Parse incoming HTTP requests (currently ignores request data)
- [ ] Restrict to GET requests only
- [ ] Load HTML from files instead of hardcoded content
- [ ] Support multiple routes and serve different files
- [ ] Handle SIGINT (Ctrl+C) for clean shutdown
- [ ] Display client IP address in logs
- [ ] Add concurrent request handling

## License

MIT License - see [LICENSE](LICENSE) file for details