# ----------------------------------------------------------------------------------------------
# S4 · Solució Exercici 2 — Càlcul recursiu del factorial (tres marcs a la pila)
# Font: Sessió Pràctiques 4 · Exercici 2. Càlcul recursiu del factorial · Solució de l'exercici 2. Càlcul recursiu del factorial
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, blt, ecall, jal, jalr, lw, mul, sw
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4x2sol
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    li   a0, 4             # a0 = nombre del qual calculem el factorial
    jal  ra, fact_rec      # Crida a la subrutina

    # a0 = 24 (4!)

    li   a7, 10            # Finalització del programa
    ecall

# ==========================================
# SUBRUTINA: fact_rec
# Entrada: a0 = n
# Sortida: a0 = n!
# ==========================================

fact_rec:
    # Comprovem el cas base
    li   t0, 1
    bgt  a0, t0, recursio  # Si n > 1, fem la crida recursiva

    li   a0, 1             # Cas base: n! = 1
    ret                     # Retorna al nivell anterior

recursio:
    # Reservem espai a la pila i desem els registres
    addi sp, sp, -16       # Reserva 16 bytes a la pila
    sw   ra, 12(sp)        # Desa l'adreça de retorn
    sw   a0, 8(sp)         # Desa el valor actual de n

    # Crida recursiva
    addi a0, a0, -1        # a0 = n - 1
    jal  ra, fact_rec      # Calcula fact_rec(n - 1)

    # Recuperem les dades de la pila
    lw   t0, 8(sp)         # Recupera el valor original de n
    lw   ra, 12(sp)        # Recupera l'adreça de retorn
    addi sp, sp, 16        # Allibera els 16 bytes reservats

    # Calculem el resultat del nivell actual
    mul  a0, t0, a0        # a0 = n * (n - 1)!
    ret                     # Retorna al nivell anterior
