# ----------------------------------------------------------------------------------------------
# S2 · Exemple 7 — Lectura i escriptura de caràcters (ecall 12 i 11) [teclat]
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 7. Lectura i escriptura de caràcters
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e7
# ----------------------------------------------------------------------------------------------
# ==========================================
# SEGMENT DE CODI
# ==========================================

.text

main:
    # Llegim un caràcter de la consola
    li a7, 12           # Servei 12: Read Char
    ecall               # a0 conté el codi ASCII

    # Incrementem el valor ASCII en una unitat
    addi a0, a0, 1      # Exemple: 65 ('A') -> 66 ('B')

    # Mostrem el caràcter resultant
    li a7, 11           # Servei 11: Print Char
    ecall

    # Finalitzem el programa
    li a7, 10
    ecall
