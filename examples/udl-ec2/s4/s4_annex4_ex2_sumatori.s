# ----------------------------------------------------------------------------------------------
# S4 · Annex 4 · Exemple 2 — Recursivitat: sumatori d'un nombre natural
# Font: Sessió Pràctiques 4 · Exercici 2. Càlcul recursiu del factorial · Exemple 2. Recursivitat: càlcul del sumatori d'un nombre natural
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, beq, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4a4e2
# ----------------------------------------------------------------------------------------------
# ==========================================================
# Programa: Càlcul recursiu del sumatori
# Descripció: Calcula la suma dels nombres naturals
#             compresos entre 1 i n.
# ==========================================================

.text
.globl main

# ==========================================================
# PROGRAMA PRINCIPAL
# ==========================================================

main:
    # Preparació de l'argument
    li   a0, 5             # a0 = nombre inicial

    # Crida a la subrutina
    jal  ra, sumatori_rec

    # a0 = 15 (5 + 4 + 3 + 2 + 1)

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================================
# SUBRUTINA: sumatori_rec
# Descripció: Calcula recursivament el sumatori de 1 a n.
# Entrada:
#   a0 = n (nombre natural)
# Sortida:
#   a0 = sumatori de 1 a n
# ==========================================================

sumatori_rec:
    # Comprovació del cas base
    beq  a0, zero, cas_base # Si n = 0, finalitza la recursió

    # Reserva d'espai a la pila i desament de dades
    addi sp, sp, -16       # Reserva 16 bytes a la pila
    sw   ra, 12(sp)        # Desa l'adreça de retorn
    sw   a0, 8(sp)         # Desa el valor actual de n

    # Crida recursiva
    addi a0, a0, -1        # a0 = n - 1
    jal  ra, sumatori_rec  # Calcula el sumatori de n - 1

    # Recuperació de les dades
    lw   t0, 8(sp)         # Recupera el valor original de n
    lw   ra, 12(sp)        # Recupera l'adreça de retorn
    addi sp, sp, 16        # Allibera els 16 bytes reservats

    # Càlcul del resultat del nivell actual
    add  a0, t0, a0        # a0 = n + sumatori(n - 1)
    ret                     # Retorna al nivell anterior

cas_base:
    li   a0, 0             # El sumatori de 0 és 0
    ret                     # Retorna al nivell anterior
