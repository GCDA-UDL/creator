# ----------------------------------------------------------------------------------------------
# Llibre §3.9 (d) — Subrutines · addi, blt, ecall, jal, jalr, lw, mul, sw
# Font: LlibreVersio4 · 3.9. Subrutines · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, blt, ecall, jal, jalr, lw, mul, sw
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_09d
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        li a0, 4          # Calculem 4! (24)
        jal ra, fact_rec

        li a7, 10
        ecall

# ==========================================
# SUBRUTINA: fact_rec
# Entrada: a0 (n)
# Sortida: a0 (n!)
# ==========================================
fact_rec:
        # Cas base (n <= 1)

li t0, 1
        bgt a0, t0, recursio      # Si n > 1, processem la recursió
        li a0, 1                  # Si n <= 1, el factorial és 1
        jr ra                     # Retornem directament

recursio:
        # Reserva de memòria i desat d'estat
        # Necessitem guardar 'ra' (perquè farem un 'jal') i 'a0'
# (perquè el multiplicarem al final)

addi sp, sp, -16          # Reservem memòria alineada a 16
# bytes a la pila
       sw ra, 12(sp)             # Protegim l'adreça de retorn
# actual
        sw a0, 8(sp)              # Protegim el valor actual de 'n'

        # Crida recursiva
        addi a0, a0, -1           # Calculem (n - 1)
        jal ra, fact_rec          # Cridem de nou la funció ->
# fact_rec(n - 1)
        # Quan aquesta línia acabi, 'a0' contindrà el resultat de
# (n-1)!

        # Restauració de dades i alliberament de pila

lw t0, 8(sp)              # Recuperem el nostre 'n' original
# des de la pila
        lw ra, 12(sp)             # Recuperem la nostra adreça de
# retorn original
        addi sp, sp, 16           # Alliberem el marc de la pila
# (Stack Frame)

        # Càlcul final del nivell

mul a0, t0, a0            # Calculem n * fact(n-1) i ho
# deixem a a0 per complir l'ABI

        jr ra                     # Tornem al nivell anterior
