# ----------------------------------------------------------------------------------------------
# S2 · Exemple 6 — Lectura i escriptura d'un nombre enter (ecall 5 i 1) [teclat]
# Font: Sessió Pràctiques 2 · Sessió de pràctiques 2: Gestió de Variables en Memòria RAM i Entrada/Sortida · Exemple pràctic 6. Lectura i escriptura d'un nombre enter
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-s2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s2&example=s2e6
# ----------------------------------------------------------------------------------------------
# ==========================================
# SEGMENT DE CODI
# ==========================================

.text

main:
    # Llegim un nombre enter de la consola
    li a7, 5            # Servei 5: Read Int
    ecall               # El resultat es desa a a0

    # Mostrem el nombre introduït
    li a7, 1            # Servei 1: Print Int
    ecall               # Imprimeix el valor de a0

    # Finalitzem el programa
    li a7, 10
    ecall
