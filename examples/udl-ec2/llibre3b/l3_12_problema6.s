# ----------------------------------------------------------------------------------------------
# Llibre §3.12 · Problema 6 — Problema introductori 6 · addi, auipc, beq, ecall, jal, jalr, lbu [teclat]
# Font: LlibreVersio4 · 3.12 Problemes introductoris · Programa complet modular
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, ecall, jal, jalr, lbu
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_12_p6
# ----------------------------------------------------------------------------------------------
# ==============================================================
# Problema 6: Comptador de vocals (Disseny Modular Integral)
# ==============================================================

.data

prompt_txt:  .asciz "Introdueix una frase en minuscules: "
result_txt:  .asciz "\nNombre de vocals trobades: "

.align 2

buffer_text: .space 64      # Zona de recepció de dades (64
# bytes)

.text

.globl main

# ==============================================================
# MAIN
# ==============================================================
main:
        # 1. Impressió del prompt

la a0, prompt_txt
        li a7, 4
        ecall

        # 2. Lectura interactiva (Read String)

la a0, buffer_text
        li a1, 64
        li a7, 8
        ecall

        # 3. Invocació de la lògica de negoci

la a0, buffer_text      # Pas del punter del búfer a la
# subrutina
        jal ra, comptar_vocals     # El resultat s'emmagatzemarà a a0
        mv s0, a0                # Salvaguarda temporal del resultat
# de la subrutina

        # 4. Impressió de la conclusió

la a0, result_txt
        li a7, 4
        ecall

        mv a0, s0                # Restauració del valor calculat
# per imprimir-lo
        li a7, 1
        ecall

        # 5. Tancament del procés

        li a7, 10
        ecall

# ==============================================================
# SUBRUTINA: comptar_vocals
# Descripció: Escaneja memòria byte a byte comptant 'a', 'e',
# 'i', 'o', 'u'.
# Paràmetres: a0 -> Adreça base de la cadena terminada en 0x00
# Retorn:     a0 -> Nombre d'ocurrències
# ==============================================================

comptar_vocals:

li t0, 0          # Acumulador general de vocals
        mv t1, a0           # Punter de navegació per memòria

bucle_escaner:

        lbu t2, 0(t1)          # Lectura del byte actual
        beqz t2, fi_escaner       # Si detectem el byte nul (0x00),
# finalitzem l'anàlisi

        # Avaluació de coincidències mitjançant salts encadenats

li t3, 97                # 'a' en ASCII
        beq t2, t3, es_vocal
        li t3, 101                 # 'e' en ASCII
        beq t2, t3, es_vocal
        li t3, 105             # 'i' en ASCII
        beq t2, t3, es_vocal
        li t3, 111               # 'o' en ASCII
        beq t2, t3, es_vocal
        li t3, 117                # 'u' en ASCII
        beq t2, t3, es_vocal

        j seguent_caracter        # Si no es compleix cap igualtat,
# saltem l'increment

es_vocal:
        addi t0, t0, 1            # Increment de l'acumulador de
# coincidències

seguent_caracter:
        addi t1, t1, 1             # Increment del punter relatiu (1
# byte)
        j bucle_escaner

fi_escaner:
mv a0, t0                 # Assignació del valor final al
# registre de retorn
        jr ra
