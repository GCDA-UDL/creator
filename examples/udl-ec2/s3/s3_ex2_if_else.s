# ----------------------------------------------------------------------------------------------
# S3 · Exemple 2 — Estructura if-else (blt + j)
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 2. Estructura if-else
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, blt, ecall
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e2
# ----------------------------------------------------------------------------------------------
.text
main:
    li t0, 8
    li t1, 5
    li t2, 0

    # Si t0 és menor que t1, saltem a l'else
    blt t0, t1, branca_else

    # IF: t0 >= t1
    li t2, 10
    j fi_condicio       # Saltem el bloc else

branca_else:
    # ELSE: t0 < t1
    li t2, 20

fi_condicio:
    # Finalització del programa
    li a7, 10
    ecall
