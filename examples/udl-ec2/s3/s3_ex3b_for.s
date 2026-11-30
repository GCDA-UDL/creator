# ----------------------------------------------------------------------------------------------
# S3 · Exemple 3b — Bucle for
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 3. Bucle for
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, ecall
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e3b
# ----------------------------------------------------------------------------------------------
.text
main:
    li t0, 0             # Inicialitzem l'índex (i = 0)
    li t1, 10            # Inicialitzem el límit
    li t2, 0             # Inicialitzem el resultat

bucle_for:
    # Si l'índex és >= 10, sortim del bucle
    bge t0, t1, fi_for

    # Cos del bucle
    addi t2, t2, 2       # Incrementem t2 en 2

    # Actualització del comptador
    addi t0, t0, 1       # Incrementem l'índex (i++)

    # Tornem al principi per avaluar la condició
    j bucle_for

fi_for:
    # Finalització del programa
    li a7, 10
    ecall
