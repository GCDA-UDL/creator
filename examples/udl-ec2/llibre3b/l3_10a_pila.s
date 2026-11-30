# ----------------------------------------------------------------------------------------------
# Llibre §3.10 (a) — Gestió de la pila: desar i restaurar ra i s0 — errata del llibre corregida
# Font: LlibreVersio4 · 3.10. Gestió de la pila · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: jal
# Errata E4 corregida: al llibre `addi sp, sp, -16` i `sw ra, 12(sp)` queden dins del paràgraf de comentari.
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_10a
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        jal ra, rut_protegida
        li a7, 10
        ecall                     # Aturada del programa principal

rut_protegida:
        # 1. Inicialització de la pila i salvaguarda de registres
        addi sp, sp, -16          # Reservem de 16 bytes a la pila
        sw ra, 12(sp)             # Desem l'adreça de retorn
        sw s0, 8(sp)              # Desem el valor original de s0

        # 2. Execució de la tasca interna
        li s0, 99                 # Ara podem modificar s0 sense
# alterar el programa principal

        # 3. Restauració del context i neteja de la memòria
        lw s0, 8(sp)              # Recuperem el s0 original
        lw ra, 12(sp)             # Recuperem on hem de tornar
        addi sp, sp, 16           # Alliberem el marc sumant el
# mateix valor
        jr ra
