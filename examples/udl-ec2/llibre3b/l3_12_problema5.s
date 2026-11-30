# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 5 — Problema introductori 5 · add, addi, ecall, jal, jalr, lw, mul, sw
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, jal, jalr, lw, mul, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p5
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 5: Invocacions niades i salvaguarda de context
# ==============================================================

.text

.globl main

main:
        li a0, 3                    # Paràmetre X = 3
        li a1, 4                        # Paràmetre Y = 4
        jal ra, suma_quadrats           # Crida a la subrutina
# principal

        # El resultat es rep a a0 (ha de ser 25). Ho imprimim per
# pantalla:

li a7, 1
        ecall

        li a7, 10
        ecall

# ==============================================================
# SUBRUTINA: suma_quadrats
# Calcula a0 = (a0^2) + (a1^2). Fa crides imbricades a
#'calcula_quadrat'.
# ==============================================================

suma_quadrats:
        # 1. Reserva del marc de memòria i salvaguarda de context

addi sp, sp, -16
        sw ra, 12(sp)        # Protecció de l'adreça de retorn
        sw s0, 8(sp)         # Protecció del registre persistent s0
        sw s1, 4(sp)       # Protecció del registre persistent s1

        mv s0, a0           # s0 = X
        mv s1, a1         # s1 = Y

        # 2. Càlcul del primer quadrat (X^2)

mv a0, s0        # Preparem el paràmetre d'entrada
        jal ra, calcula_quadrat
        mv s0, a0           # s0 = resultat de X^2

        # 3. Càlcul del segon quadrat (Y^2)

mv a0, s1          # Preparem el paràmetre d'entrada
        jal ra, calcula_quadrat
        mv s1, a0          # s1 = resultat de Y^2

        # 4. Suma final (respectant l'ABI de retorn a a0)

add a0, s0, s1

        # 5. Restauració de registres i alliberament de pila

lw s1, 4(sp)
        lw s0, 8(sp)
        lw ra, 12(sp)
        addi sp, sp, 16
        jr ra                # Retorn al procediment principal

# ==============================================================
# SUBRUTINA: calcula_quadrat
# Calcula a0 = a0 * a0 (Subrutina fulla, no requereix marc de
# pila)
# ==============================================================

calcula_quadrat:
    mul a0, a0, a0       # Execució matemàtica directa
    jr ra                 # Retorn immediat
