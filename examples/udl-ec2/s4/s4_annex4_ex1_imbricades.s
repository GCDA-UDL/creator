# ----------------------------------------------------------------------------------------------
# S4 · Annex 4 · Exemple 1 — Crides imbricades a subrutines (ra desat a la pila)
# Font: Sessió Pràctiques 4 · Exercici 2. Càlcul recursiu del factorial · Exemple 1. Crides imbricades a subrutines
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-s4» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s4&example=s4a4e1
# ----------------------------------------------------------------------------------------------
# ==========================================================
# Programa: Crides imbricades a subrutines
# Descripció: Mostra com preservar l'adreça de retorn
#             quan una subrutina crida una altra funció.
# ==========================================================

.text
.globl main

# ==========================================================
# PROGRAMA PRINCIPAL
# ==========================================================

main:
    # Crida a la primera subrutina
    jal  ra, func_pare

    # a0 = 42 (valor retornat per func_fill)

    # Finalització del programa
    li   a7, 10
    ecall

# ==========================================================
# SUBRUTINA: func_pare
# Descripció: Crida func_fill i retorna al programa principal.
# Sortida:
#   a0 = valor retornat per func_fill
# ==========================================================

func_pare:
    # Reserva d'espai a la pila i desament de ra
    addi sp, sp, -16       # Reserva 16 bytes a la pila
    sw   ra, 12(sp)        # Desa l'adreça de retorn a main

    # Crida a la segona subrutina
    jal  ra, func_fill     # Sobreescriu el registre ra

    # Recuperació de l'adreça de retorn
    lw   ra, 12(sp)        # Recupera l'adreça de retorn a main
    addi sp, sp, 16        # Allibera els 16 bytes reservats

    ret                     # Retorna al programa principal

# ==========================================================
# SUBRUTINA: func_fill
# Descripció: Retorna el valor enter 42.
# Sortida:
#   a0 = 42
# ==========================================================

func_fill:
    li   a0, 42            # Valor de retorn
    ret                     # Retorna a func_pare
