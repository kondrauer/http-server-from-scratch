; TODO: print client address
; TODO: only accept GET
; TODO: read HTML from file?
; TODO: multiple routes possible (load files based on route name)
; TODO: handle strg+c cleanly
; syscall numbers
%define SYS_EXIT    1
%define SYS_WRITE   4
%define SYS_CLOSE   6
%define SYS_SOCKET  359
%define SYS_BIND    361
%define SYS_LISTEN  363
%define SYS_ACCEPT4 364
; other constants
%define AF_INET     2
%define SOCK_STREAM 1
%define INADDR_ANY  0
%define STDOUT      1

section .data
    sockfd dd 0
    clientfd dd 0
    port dw 8080
    startup_success db "Server listens on 0.0.0.0:8080", 0xA, 0x0 ; line feed and null terminator
    startup_success_len equ $ - startup_success
    accept_success db "Accepted new connection", 0xA, 0x0
    accept_success_len equ $ - accept_success
    connection_closed db "Closed connection", 0xA, 0x0
    connection_closed_len equ $ - connection_closed
    html db "HTTP/1.1 200 OK", 0xD, 0xA
         db "Content-Type: text/html", 0xD, 0xA
         db "Content-Length: 101", 0xD, 0xA, 0xD, 0xA
         db "<html><body><h1>Hello, World!</h1>"
         db "<p>This is a simple assembly web server on Linux.</p></body></html>"
    html_len equ $ - html
    bind_error db "error binding the address", 0xA, 0x0
    bind_error_len equ $ - bind_error

section .bss            ; block started by symbol => unitialized data
    sockaddr resb 16    ; reserve 16 bytes for:
                        ; struct sockaddr {
                        ;   sa_family_t sa_family;
                        ;   char        sa_data[14]; 
                        ; }
                        ; for sa_data values in ipv4 case, see https://manpages.debian.org/unstable/manpages/ip.7.en.html
    client_addr resb 16 ; offset 0:  sa_family   (2 bytes)
                        ; offset 2:  sa_port     (2 bytes, network order)
                        ; offset 4:  sa_addr     (4 bytes, network order)
                        ; offset 8:  sa_zero     (8 bytes)
    

section .text
    global _start

_start:
   ; Create socket
    mov eax, SYS_SOCKET  ; set eax to 359 => system call number sys_socket
    mov ebx, AF_INET     ; set ebx register to 2 => domain: AF_INET
    mov ecx, SOCK_STREAM ; set ecx register to 0 => type: SOCK_STREAM
    mov edx, 0           ; set edx register to 0 => protocol
    int 0x80             ; trigger interrupt
    mov [sockfd], eax    ; set sockfd (file descriptor) to eax (return value of SYS_SOCKET)

    ; we need port in network byte order, which is big endian
    ; x86 stores in little endian by default
    mov ax, [port]
    xchg al, ah

    ; prepare sockaddr struct
    mov word [sockaddr], AF_INET       ; must be AF_INET (as above)
    mov word [sockaddr+2], ax          ; port
    mov dword [sockaddr+4], INADDR_ANY ; 0.0.0.0

    ; bind to port 8080
    mov eax, SYS_BIND
    mov ebx, [sockfd]
    mov ecx, sockaddr
    mov edx, 16
    int 0x80
    test eax, eax
    js bind_failed

    ; listen for connections
    mov eax, SYS_LISTEN
    mov ebx, [sockfd]
    mov ecx, 5          ; max backlog of connections
    int 0x80

    ; print startup message
    push startup_success_len
    push startup_success
    call print_message
    add esp, 8 

accept_loop:
    ; accept connection
    mov eax, SYS_ACCEPT4
    mov ebx, [sockfd]
    mov ecx, client_addr
    mov edx, 16
    int 0x80
    mov [clientfd], eax

    ; print accept message
    push accept_success_len
    push accept_success
    call print_message
    add esp, 8

    ; send message to client
    mov eax, SYS_WRITE
    mov ebx, [clientfd]
    mov ecx, html
    mov edx, html_len
    int 0x80

    ; close connection
    mov eax, SYS_CLOSE
    mov ebx, [clientfd]
    int 0x80

    ; print close message
    push connection_closed_len
    push connection_closed
    call print_message
    add esp, 8

    jmp accept_loop

print_message:
    push ebp           ; stack layout after push ebp:
    mov ebp, esp       ; arg1
                       ; arg2
                       ; ret
                       ; "old" ebp <- esp, ebp
                       ; why even bother to push ebp, when we have esp?
                       ; -> so we can do something like sub esp, 12 to reserve 12 bytes for local variables without losing track of the args etc

    mov eax, SYS_WRITE
    mov ebx, STDOUT
    mov ecx, [ebp+8]   ; 8 bytes "above ebp"
    mov edx, [ebp+12]  ; the "old ebp" and return address are also on the stack 4 bytes (32bit) each
    int 0x80

    mov esp, ebp       ; this is optional in this case, just for showcase
    pop ebp            ; put "old" ebp back in ebp register
    ret                ; return (if you want to clean up N bytes of args here instead of at the caller just do "ret N", ie. ret 8 in this case)
                       ; reminder: for strings we do not store the actual string, only the starting address. Thus they only take 4 bytes (as we are using 32 bit registers here) regardless of length.      


bind_failed:
    ; Print error message
    push bind_error_len
    push bind_error
    call print_message
    add esp, 8

exit:
    mov eax, SYS_EXIT
    mov ebx, 0
    int 0x80
