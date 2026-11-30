# ----------------------------------------------------------------------------------------------
# Llibre §3.10 (b) — Gestió de la pila · addi, ecall, jal, jalr, lui, lw, sw
# Font: LlibreVersio4 · 3.10. Gestió de la pila · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall, jal, jalr, lui, lw, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_10b
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        jal ra, rut_locals
        li a7, 10
        ecall

rut_locals:
        # Reservem 32 bytes: 16 per complir l'ABI (ra, s0) + 16
# per dades locals

        addi sp, sp, -32
        sw ra, 28(sp)

        # Ara l'espai des del 0(sp) fins al 15(sp) és una zona de
# treball lliure i local (L'espai entre 0(sp) i 15(sp)
# actua com a vector/memòria dinàmica local)

        li t0, 2048
        sw t0, 0(sp)      # Guardem una variable temporal dins de
# la pila

        # Restauració i desallotjament de la memòria local

        lw ra, 28(sp)
        addi sp, sp, 32      # Alliberament de tots els 32 bytes
        jr ra
