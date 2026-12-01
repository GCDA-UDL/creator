# ----------------------------------------------------------------------------------------------
# S2 · Exemple 5 — Impressió d'un missatge per consola (ecall 4)
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 5. Impressió d'un missatge per consola
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e5
# ----------------------------------------------------------------------------------------------
# ==========================================
# 1. SEGMENT DE DADES
# ==========================================

.data

missatge: .asciz "Sistema iniciat correctament.\n"

# ==========================================
# 2. SEGMENT DE CODI
# ==========================================

.text

main:
    # Carreguem l'adreça del missatge
    la a0, missatge

    # Mostrem el missatge per consola
    li a7, 4            # Servei 4: Print String
    ecall

    # Finalitzem el programa
    li a7, 10           # Servei 10: Exit
    ecall
