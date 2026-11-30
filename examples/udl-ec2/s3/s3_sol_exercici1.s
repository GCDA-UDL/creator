# ----------------------------------------------------------------------------------------------
# S3 · Solució Exercici 1 — Comparació de dos nombres
# Font: Sessió Pràctiques 3 · Exercici 4. Recorregut i modificació d'una cadena de text · Solució de l'exercici 1. Comparació de dos nombres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, blt, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3x1sol
# ----------------------------------------------------------------------------------------------
.data
numero1: .word 12
numero2: .word 8
maxim:   .word 0

.text
main:
    la   t0, numero1
    lw   t1, 0(t0)          # t1 = primer nombre

    la   t0, numero2
    lw   t2, 0(t0)          # t2 = segon nombre

    blt  t1, t2, branca_else # Si t1 < t2, salta a else

    # IF: numero1 >= numero2
    mv   t3, t1             # t3 = numero1
    j    fi_condicio

branca_else:
    # ELSE: numero1 < numero2
    mv   t3, t2             # t3 = numero2

fi_condicio:
    la   t0, maxim
    sw   t3, 0(t0)          # Guarda el valor més gran

    li   a7, 10
    ecall
