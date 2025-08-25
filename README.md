# Http Server From Scratch

Trivial http server implementation in assembly for syscall practice on 32-bit linux.

Some further reading materials/sources:

- [x86 assembly guide](https://flint.cs.yale.edu/cs421/papers/x86-asm/asm.html)
- [x86 instructions overview](https://www.felixcloutier.com/x86/)
- [manpages](https://manpages.debian.org/)
- [syscall-32 table](https://github.com/torvalds/linux/blob/v6.16-rc1/arch/x86/entry/syscalls/syscall_32.tbl)

## How to assemble and link

```bash
nasm -f elf -F dwarf -g server.asm

ld -m elf_i386 -o server server.o
```