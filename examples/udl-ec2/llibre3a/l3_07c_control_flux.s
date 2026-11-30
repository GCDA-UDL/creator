# ----------------------------------------------------------------------------------------------
# Llibre §3.7 (c) — Control de flux i traducció d'estructures de programació · addi, beq, bge, ecall
# Font: LlibreVersio4 · 3.7. Control de flux i traducció d’estructures de programació · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_07c
# ----------------------------------------------------------------------------------------------
.text
main:
        li t0, 5           # Inicialitzem la variable a 5

bucle_while:
        # Condició de sortida: si t0 és menor o igual a 0, sortim
# del bucle

        blez t0, fi_while

        # Cos del bucle

        addi t0, t0, -1      # Restem 1 (t0--)

        # Retorn incondicional al principi per tornar a avaluar

        j bucle_while

fi_while:
        # L'execució continua amb normalitat des d'aquí
    li a7, 10
    ecall
