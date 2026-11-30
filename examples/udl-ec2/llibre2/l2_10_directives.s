# ----------------------------------------------------------------------------------------------
# Llibre §2.10 — Directives de l'assemblador: .align, .word, .asciz, .space
# Font: LlibreVersio4 · 2.10. Directives de l’assemblador · Exemple
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw
# CREATOR: Examples › «udl-ec2-llibre2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre2&example=l2_10
# ----------------------------------------------------------------------------------------------
# Definim el segment de dades estàtiques
.data

# Assegurem que la variable següent estigui alineada a 4 bytes
# (22)

.align 2
edat_mitjana: .word 25          # Guardem una paraula de 32 bits
# amb el valor 25
# Definim una cadena de text per mostrar a l'usuari.
# .asciz afegeix automàticament el byte nul al final.

missatge_benvinguda: .asciz "Hola, RISC-V!"

# Reservem un petit espai buit de 16 bytes per a futurs càlculs
# temporals

buffer_dades: .space 16

# Saltem al segment de codi executable

.text
.globl main

main:
# A partir d'aquí, utilitzarem l'etiqueta 'edat_mitjana'
# per carregar la dada cap al banc de registres a través
# del segment .data.

la t0, edat_mitjana     # Carreguem a t0 l'adreça de la
# variable identificada amb
# l'etiqueta edat_mitjana
lw t1, 0(t0)              # Carreguem a t1 el valor #emmagatzemat en aquesta adreça,
#que és 25
    li a7, 10
    ecall
