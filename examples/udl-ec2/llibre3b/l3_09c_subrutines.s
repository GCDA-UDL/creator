# ----------------------------------------------------------------------------------------------
# Llibre §3.9 (c) — Subrutines · addi, beq, blt, ecall, jal, jalr, mul
# Font: LlibreVersio4 · 3.9. Subrutines · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, blt, ecall, jal, jalr, mul
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_09c
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        li a0, 5       # Volem calcular el factorial de 5 (5! = 120)
        jal ra, fact_iter

        li a7, 10
        ecall

# ==========================================
# SUBRUTINA: fact_iter
# Entrada: a0 (n)
# Sortida: a0 (n!)
# ==========================================
fact_iter:
        li t0, 1      # Acumulador del resultat (comença a 1)
        li t1, 1       # Comptador d'iteracions (i = 1)

bucle_fact:
        bgt t1, a0, fi_fact_iter      # Si el comptador supera 'n',
# hem acabat
        mul t0, t0, t1                # Resultat = Resultat *
# Comptador
        addi t1, t1, 1                # Comptador++
        j bucle_fact

fi_fact_iter:
        mv a0, t0      # Movem el resultat acumulat al calaix de
# sortida a0
        jr ra
