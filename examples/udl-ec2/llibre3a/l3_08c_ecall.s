# ----------------------------------------------------------------------------------------------
# Llibre §3.8 (c) — Entrada i sortida mitjançant ecall · addi, ecall [teclat]
# Font: LlibreVersio4 · 3.8. Entrada i sortida mitjançant ecall · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_08c
# ----------------------------------------------------------------------------------------------
.text

main:
        # 1. Llegim un sol caràcter del teclat (Servei 12: Read
# Char)

li a7, 12
        ecall     # 'a0' conté el valor ASCII (ex: 65 per a la
# 'A')

        # 2. Operació interna: Sumem 1 per passar al següent
# caràcter

addi a0, a0, 1    # 'a0' ara val 66 (la 'B')

        # 3. Imprimim el resultat en format caràcter (Servei 11:
# Print Char)

li a7, 11
        ecall

        # 4. Finalització

li a7, 10
        ecall
