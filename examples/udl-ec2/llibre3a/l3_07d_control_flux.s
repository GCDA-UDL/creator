# ----------------------------------------------------------------------------------------------
# Llibre §3.7 (d) — Control de flux i traducció d'estructures de programació · addi, beq, bge, ecall
# Font: LlibreVersio4 · 3.7. Control de flux i traducció d’estructures de programació · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_07d
# ----------------------------------------------------------------------------------------------
.text
main:
        li t0, 0            # Inicialitzem l'índex (i = 0)
        li t1, 10            # Inicialitzem el límit de control

bucle_for:
        # Condició de sortida: si índex (t0) és >= límit (t1),
# trenquem el bucle

        bge t0, t1, fi_for

        # Cos del bucle

addi t2, t2, 2      # Operació interna matemàtica

        # Actualització del comptador

        addi t0, t0, 1     # Incrementem l'índex (i++)
        j bucle_for        # Tornem a dalt

fi_for:
        # L'execució continua amb normalitat des d'aquí
    li a7, 10
    ecall
