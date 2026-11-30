# ----------------------------------------------------------------------------------------------
# Llibre §3.9 (b) — Subrutines · addi, bge, ecall, jal, jalr
# Font: LlibreVersio4 · 3.9. Subrutines · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, bge, ecall, jal, jalr
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_09b
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        li a0, 42
        li a1, 89
        jal ra, func_maxim

        # Sortida. 'a0' ara contindrà 89.

li a7, 10
        ecall

# ==========================================
# SUBRUTINA: func_maxim
# Entrada: a0, a1
# Sortida: a0 (El valor més gran)
# ==========================================
func_maxim:
        # Si a0 és més gran o igual que a1, ja el tenim a lloc.
# Saltem.

        bge a0, a1, fi_maxim

        # Si a1 és més gran, el copiem cap al registre de retorn
# a0

mv a0, a1

fi_maxim:
        jr ra       # Retorn
