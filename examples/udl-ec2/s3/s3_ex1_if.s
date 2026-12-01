# ----------------------------------------------------------------------------------------------
# S3 · Exemple 1 — Estructura if (bne)
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 1. Estructura if
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, bne, ecall
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e1
# ----------------------------------------------------------------------------------------------
.text
main:
    li t0, 5
    li t1, 5
    li t2, 0

    # Invertim la condició: si t0 i t1 són diferents,
    # saltem el bloc d'instruccions de l'if
    bne t0, t1, fi_if

    # Només s'executa si t0 i t1 són iguals
    addi t2, t2, 1

fi_if:
    # Finalització del programa
    li a7, 10
    ecall
