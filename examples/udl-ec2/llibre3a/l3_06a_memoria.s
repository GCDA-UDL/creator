# ----------------------------------------------------------------------------------------------
# Llibre §3.6 (a) — Accés a memòria · addi, auipc, ecall, lw, sw
# Font: LlibreVersio4 · 3.6. Accés a memòria · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_06a
# ----------------------------------------------------------------------------------------------
.data

.align 2
valors: .word 100, 200, 300       # Tres paraules consecutives
# (ocupa 12 bytes en total)

.text
main:

    la s0, valors        # s0 és l'adreça base (apunta al 100)

    lw t0, 0(s0)           # Desplaçament 0: llegeix el primer
# element (100)
    lw t1, 4(s0)       # Desplaçament 4: llegeix el segon
# element (200)
    lw t2, 8(s0)        # Desplaçament 8: llegeix el tercer
# element (300)

     # Ara desem el valor '200' (t1) a la tercera posició,
# sobreescrivint el '300'

    sw t1, 8(s0)
    li a7, 10
    ecall
