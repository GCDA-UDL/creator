# ----------------------------------------------------------------------------------------------
# S4 · Exemple 1 — Suma mitjançant una subrutina (jal / ret)
# Font: Sessió Pràctiques 4 · Sessió de pràctiques 4: Conveni de Crida i Gestió de la Pila (Stack) · Exemple pràctic 1. Suma mitjançant una subrutina
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, jal, jalr
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4e1
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
    # Pas de paràmetres
    li   a0, 15             # a0 = primer argument
    li   a1, 20             # a1 = segon argument

    # Crida a la subrutina
    jal  ra, func_suma      # Desa l'adreça de retorn a ra

    # a0 = 35 (resultat de la suma)

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================
# SUBRUTINA: func_suma
# Entrada: a0, a1
# Sortida: a0 = a0 + a1
# ==========================================

func_suma:
    add  a0, a0, a1         # Suma els dos arguments
    ret                     # Retorna al programa principal
