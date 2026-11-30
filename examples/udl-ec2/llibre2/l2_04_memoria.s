# ----------------------------------------------------------------------------------------------
# Llibre §2.4 — Organització de la memòria: .data, pila (sp) i la/lw/sw
# Font: LlibreVersio4 · 2.4. Organització de la memòria
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-llibre2» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre2&example=l2_04
# ----------------------------------------------------------------------------------------------
.data

# Segment de dades: definim la memòria estàtica.
# Alineem a 4 bytes (22) i desem una paraula numèrica.

.align 2
puntuacio: .word 100

.text
# Segment de codi: on resideixen les instruccions del procés.
main:
      # 1. Llegim la dada fixa del segment .data a través d'un punter

    la t0, puntuacio    # Carreguem l'adreça de la variable a t0
    lw t1, 0(t0)        # Llegim el valor (100) cap al registre t1

# 2. Necessitem espai temporal. Reservem memòria a la pila
# (Stack).
      # El punter creix cap a adreces inferiors, per això restem.
      # Restem exactament 16 bytes per complir amb l'alineació
# obligatòria.

    addi sp, sp, -16

      # 3. Desem els registres que volem protegir dins l'espai que
# hem creat

    sw ra, 12(sp)          # Desem l'adreça de retorn a prop de la
# base
    sw s0, 8(sp)            # Desem el registre preservat s0 per
# utilitzar-lo

      # (El programa continuaria)
    li a7, 10
    ecall
