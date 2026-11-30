# ----------------------------------------------------------------------------------------------
# Llibre §3.7 (b) — Control de flux i traducció d'estructures de programació · addi, beq, blt, ecall
# Font: LlibreVersio4 · 3.7. Control de flux i traducció d’estructures de programació · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, blt, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_07b
# ----------------------------------------------------------------------------------------------
.text
main:
        # Condició d'entrada. Si t0 és més petit que t1 (blt),
# saltem a L'ELSE

blt t0, t1, branca_else

        #  IF

li t2, 10          # Assignem 10
        j fi_condicio        # Salt incondicional! Obligatori per
# esquivar l'else

        #  ELSE

branca_else:
        li t2, 20          # Assignem 20

fi_condicio:
        # L'execució continua amb normalitat des d'aquí
    li a7, 10
    ecall
