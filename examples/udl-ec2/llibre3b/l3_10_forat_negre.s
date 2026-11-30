# ----------------------------------------------------------------------------------------------
# Llibre §3.10 · forat negre — Recursió infinita: NOMÉS Step (no premeu Run); la pila baixa 16 bytes a cada crida (Memory › STACK)
# Font: LlibreVersio4 · 3.10. Gestió de la pila · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, jal, sw
# AVÍS: RECURSIÓ INFINITA INTENCIONADA (§3.10): feu servir Step, no Run. Cada crida reserva 16 bytes de pila i mai els allibera.
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_10_forat
# ----------------------------------------------------------------------------------------------
.text

.globl main

main:
        jal ra, forat_negre       # Crida a una funció amb recursió
# infinita
li a7, 10
        ecall

forat_negre:
        # Reserva ininterrompuda de 16 bytes a cada invocació
#sense alliberament

addi sp, sp, -16
        sw ra, 12(sp)

        # Crida recursiva SENSE condició de parada

jal ra, forat_negre

        # El processador mai arribarà aquí. La pila creixerà
# inexorablement cap avall
        # fins a envair la memòria de dades o provocar el bloqueig
# fatal del simulador.

lw ra, 12(sp)
        addi sp, sp, 16
        jr ra
