# ----------------------------------------------------------------------------------------------
# S3 · Exemple 3a — Bucle while
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 3. Bucle while
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, ecall
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e3a
# ----------------------------------------------------------------------------------------------
.text
main:
    li t0, 5             # Inicialitzem t0 a 5

bucle_while:
    # Si t0 <= 0, sortim del bucle
    blez t0, fi_while

    # Cos del bucle
    addi t0, t0, -1      # Decrementem t0 en una unitat

    # Tornem al principi per avaluar la condició
    j bucle_while

fi_while:
    # Finalització del programa
    li a7, 10
    ecall
