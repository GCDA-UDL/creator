# ----------------------------------------------------------------------------------------------
# Llibre §3.9 (a) — Subrutines · add, addi, ecall, jal, jalr
# Font: LlibreVersio4 · 3.9. Subrutines · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, ecall, jal, jalr
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_09a
# ----------------------------------------------------------------------------------------------
.text
.globl main

main:
        # 1. Pas de paràmetres a l'ABI (a0 i a1)

li a0, 15
        li a1, 20

        # 2. Crida a la subrutina. 'jal' desa la línia de retorn a
# 'ra'

jal ra, func_suma

        # 3. Finalització del procés

li a7, 10
        ecall

# ==========================================
# SUBRUTINA: func_suma
# Entrada: a0, a1
# Sortida: a0 (a0 + a1)
# ==========================================
func_suma:

        add a0, a0, a1     # Sumem els arguments i deixem el
# resultat a a0
        jr ra                # Tornem al programa principal
