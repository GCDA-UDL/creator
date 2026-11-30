# ----------------------------------------------------------------------------------------------
# Llibre §3.6 (c) — Còpia byte a byte d'un vector (lbu/sb) — errata del llibre corregida
# Font: LlibreVersio4 · 3.6. Accés a memòria · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Errata E3 corregida: al llibre `li a7, 10 ecall` apareix en una sola línia.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_06c
# ----------------------------------------------------------------------------------------------
.data

origen:  .byte 10, 20, 30, 40, 50
desti:   .space 5         # Reservem 5 bytes buits

.text
main:

     la s0, origen         # Punter a les dades d'origen
     la s1, desti          # Punter a l'espai buit
     li t0, 0            # Comptador/Índex (i = 0)
     li t1, 5              # Límit d'elements

bucle_copia:
     beq t0, t1, fi_copia  # Si l'índex arriba a 5, hem acabat

     # Calculem les adreces efectives per a aquesta iteració

     add t2, s0, t0       # Adreça origen = base origen + índex
     add t3, s1, t0       # Adreça destí = base destí + índex

     # Llegim de l'origen i escrivim al destí (1 byte en cada
     # iteració)

     lbu t4, 0(t2)        # Llegim la dada d'origen
     sb t4, 0(t3)       # La desem a l'espai de destinació

     # Incrementem l'índex per saltar al següent byte

     addi t0, t0, 1
     j bucle_copia         # Tornem a començar el bucle

fi_copia:
      # Finalització normativa del procés (Servei 10: Exit)

    li a7, 10
    ecall
