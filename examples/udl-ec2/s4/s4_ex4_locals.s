# ----------------------------------------------------------------------------------------------
# S4 · Exemple 4 — Subrutina amb variables locals
# Font: Sessió Pràctiques 4 · Sessió de pràctiques 4: Conveni de Crida i Gestió de la Pila (Stack) · Exemple pràctic 4. Subrutina amb variables locals
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4e4
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    # Crida a la subrutina
    jal  ra, rut_locals

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================
# SUBRUTINA: rut_locals
# Reserva de memòria local a la pila
# ==========================================
rut_locals:
    # Reservem espai a la pila
    addi sp, sp, -32       # Reserva 32 bytes
    sw   ra, 28(sp)        # Desa l'adreça de retorn

    # Vector local de 4 enters (16 bytes)
    li   t0, 10
    sw   t0, 0(sp)         # vector[0] = 10

    li   t0, 20
    sw   t0, 4(sp)         # vector[1] = 20

    li   t0, 30
    sw   t0, 8(sp)         # vector[2] = 30

    li   t0, 40
    sw   t0, 12(sp)        # vector[3] = 40

    # Accedim als elements del vector local
    lw   t1, 0(sp)         # t1 = vector[0]
    lw   t2, 4(sp)         # t2 = vector[1]
    add  t3, t1, t2        # t3 = 30

    # Restaurem el registre i alliberem la pila
    lw   ra, 28(sp)        # Recupera l'adreça de retorn
    addi sp, sp, 32        # Allibera els 32 bytes reservats

    ret                     # Retorna al programa principal
