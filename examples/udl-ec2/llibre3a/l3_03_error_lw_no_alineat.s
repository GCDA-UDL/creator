# ----------------------------------------------------------------------------------------------
# Llibre §3.3 · error intencionat — lw sobre una adreça no alineada: el motor llança l'excepció (la web s'atura sense missatge)
# Font: LlibreVersio4 · 3.3. Execució i depuració · Pas de paràmetres
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc
# AVÍS: ERROR INTENCIONAT (§3.3): el `lw` a 0x00200001 llança «The memory must be aligned»; avui la web no mostra cap missatge.
# CREATOR: Examples › «udl-ec2-llibre3a» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3a&example=l3_03_err
# ----------------------------------------------------------------------------------------------
.data
.align 2
variable: .word 0x11223344

.text
main:

# 1. Carreguem correctament l'adreça de la variable al
# registre a0

    la a0, variable

        # 2. Induïm un error lògic de forma intencionada:
        # Sumem 1 a l'adreça base, trencant l'alineació
# obligatòria de 4 bytes. A la pestanya Registers veurem
# com a0 passa de 0x00200000 a 0x00200001

    addi a0, a0, 1

# 3. Executem un 'Step' sobre aquesta instrucció de
# càrrega. L'arquitectura espera adreces múltiples de 4
# per a un lw (Load Word).
        # En intentar llegir des de 0x00200001, el maquinari
# fallarà i el simulador aturarà el procés assenyalant
# l'excepció (Load Address Misaligned).

    lw t0, 0(a0)

        # Tancament

    li a7, 10
    ecall
