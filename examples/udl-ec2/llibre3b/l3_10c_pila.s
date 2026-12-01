# ----------------------------------------------------------------------------------------------
# Llibre §3.10 (c) — Gestió de la pila · addi, ecall, jal, jalr, lw, sw
# Font: LlibreVersio4 · 3.10. Gestió de la pila · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall, jal, jalr, lw, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_10c
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        jal ra, func_pare      # Primera crida (ra apunta a
# main+4)
        li a7, 10
        ecall

func_pare:
        addi sp, sp, -16
        sw ra, 12(sp)             # Obligatori: guarda de l'adreça de
# retorn abans de sobreescriure-la
        jal ra, func_fill         # Segona crida (Sobreescriu 'ra'
# perquè apunti a func_pare+8)

        lw ra, 12(sp)             # Recuperem el 'ra' original (el de
# main)
        addi sp, sp, 16        # Alliberament de la pila
        jr ra

func_fill:
        # Subrutina fulla: en no fer crides addicionals, no
# necessita protegir el seu 'ra'

li a0, 42
        jr ra
