# ----------------------------------------------------------------------------------------------
# S4 · Exemple 2 — Màxim de dos nombres mitjançant una subrutina
# Font: Sessió Pràctiques 4 · Sessió de pràctiques 4: Conveni de Crida i Gestió de la Pila (Stack) · Exemple pràctic 2. Calcular el màxim de dos nombres mitjançant una subrutina
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, bge, ecall, jal, jalr
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4e2
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    # Pas de paràmetres
    li   a0, 42             # a0 = primer argument
    li   a1, 89             # a1 = segon argument

    # Crida a la subrutina
    jal  ra, func_maxim     # Desa l'adreça de retorn a ra

    # a0 = 89 (valor més gran)

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================
# SUBRUTINA: func_maxim
# Entrada: a0, a1
# Sortida: a0 = valor més gran
# ==========================================

func_maxim:
    bge  a0, a1, fi_maxim   # Si a0 >= a1, mantenim a0
    mv   a0, a1             # Si a1 > a0, copiem a1 a a0

fi_maxim:
    ret                     # Retorna al programa principal
