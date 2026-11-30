# ----------------------------------------------------------------------------------------------
# S4 · Exemple 3 — Desar i restaurar registres a la pila — mireu Memory › STACK
# Font: Sessió Pràctiques 4 · Sessió de pràctiques 4: Conveni de Crida i Gestió de la Pila (Stack) · Exemple pràctic 3. Desar i restaurar registres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4e3
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    # Crida a la subrutina
    jal  ra, rut_protegida

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================
# SUBRUTINA: rut_protegida
# Desament i restauració de ra i s0
# ==========================================

rut_protegida:
    # Reservem espai a la pila i desem els registres
    addi sp, sp, -16       # Reserva 16 bytes a la pila
    sw   ra, 12(sp)        # Desa l'adreça de retorn
    sw   s0, 8(sp)         # Desa el valor original de s0

    # Cos de la subrutina
    li   s0, 99            # Modifica temporalment s0

    # Restaurem els registres i alliberem la pila
    lw   s0, 8(sp)         # Recupera el valor original de s0
    lw   ra, 12(sp)        # Recupera l'adreça de retorn
    addi sp, sp, 16        # Allibera els 16 bytes reservats

    ret                     # Retorna al programa principal
