# ----------------------------------------------------------------------------------------------
# Llibre §3.7 (a) — Control de flux i traducció d'estructures de programació · addi, bne, ecall
# Font: LlibreVersio4 · 3.7. Control de flux i traducció d’estructures de programació · Exemples
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, bne, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_07a
# ----------------------------------------------------------------------------------------------
.text
main:
# Invertim la lògica: Si NO són iguals, saltem el codi
# intern (bne)

bne t0, t1, fi_if

        # Aquest codi només s'executa si el salt bne ha fracassat
# (són iguals)

addi t2, t2, 1

fi_if:
        # L'execució continua amb normalitat des d'aquí
    li a7, 10
    ecall
