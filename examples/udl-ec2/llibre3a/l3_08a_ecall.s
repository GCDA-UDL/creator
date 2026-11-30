# ----------------------------------------------------------------------------------------------
# Llibre §3.8 (a) — Entrada i sortida mitjançant ecall · addi, auipc, ecall
# Font: LlibreVersio4 · 3.8. Entrada i sortida mitjançant ecall · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_08a
# ----------------------------------------------------------------------------------------------
.data

missatge: .asciz "Sistema iniciat correctament.\n"

.text

main:
        # 1. Preparem els paràmetres (Adreça del text)

la a0, missatge      # 'a0' actua com a punter cap al segment
# de dades

        # 2. Definim el codi del servei

li a7, 4           # 4 = Print String

        # 3. Cedim el control a l'entorn

ecall

        # 4. Tancament obligatori

li a7, 10     # 10 = Exit
        ecall
