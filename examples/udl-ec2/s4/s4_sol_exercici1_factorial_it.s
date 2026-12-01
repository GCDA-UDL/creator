# ----------------------------------------------------------------------------------------------
# S4 · Solució Exercici 1 — Càlcul iteratiu del factorial (mul)
# Font: Sessió Pràctiques 4 · Exercici 2. Càlcul recursiu del factorial · Solució de l'exercici 1. Càlcul iteratiu del factorial
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, blt, ecall, jal, jalr, mul
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4x1sol
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    li   a0, 5             # a0 = nombre del qual calculem el factorial
    jal  ra, fact_iter     # Crida a la subrutina

    # a0 = 120 (5!)

    li   a7, 10            # Finalització del programa
    ecall

# ==========================================
# SUBRUTINA: fact_iter
# Entrada: a0 = n
# Sortida: a0 = n!
# ==========================================

fact_iter:
    li   t0, 1             # t0 = acumulador del resultat
    li   t1, 1             # t1 = comptador (i = 1)

bucle_fact:
    bgt  t1, a0, fi_fact   # Si i > n, hem acabat

    mul  t0, t0, t1        # Acumula el producte
    addi t1, t1, 1         # Incrementa el comptador (+1)
    j    bucle_fact        # Torna a avaluar la condició

fi_fact:
    mv   a0, t0            # Copia el resultat al registre de retorn
    ret                     # Retorna al programa principal
