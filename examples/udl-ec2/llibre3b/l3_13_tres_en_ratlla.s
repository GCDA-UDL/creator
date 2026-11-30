# ----------------------------------------------------------------------------------------------
# Llibre §3.13 · Tres en Ratlla — Cas pràctic complet: els quatre blocs del llibre units (294 línies); partida per teclat
# Font: LlibreVersio4 · 3.13 Cas pràctic: Tres en Ratlla · Programa complet modular (4 blocs units)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Entrada per teclat: quan el programa s'aturi, escriviu al terminal i premeu Intro.
# CREATOR: Examples › «udl-ec2-llibre3b» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-llibre3b&example=l3_13
# ----------------------------------------------------------------------------------------------
.data
# =========================================================
# SEGMENT DE DADES
# Definicions de matrius i variables estàtiques en memòria
# =========================================================

# Seqüència ANSI combinada: neteja de pantalla (ESC [ 2 J) i retorn
# del cursor a l'origen (ESC [ H)
# Cada valor representa el codi ASCII decimal d'un caràcter:
# 27 = ESC, 91 = '[', 50 = '2', 74 = 'J', 72 = 'H', 0 = byte nul
# (fi de cadena)
# (Per a una explicació exhaustiva d'aquestes seqüències, vegeu
#l'Annex C)

clear_ansi: .byte 27, 91, 50, 74, 27, 91, 72, 0

# El tauler s'inicialitza exclusivament amb el caràcter '_' (ASCII 95)
tauler:     .string "_________"

# Índexs de les 8 línies guanyadores (Escrit de forma segura pel parser)
win_lines:
    # Files
    .byte 0, 1, 2
    .byte 3, 4, 5
    .byte 6, 7, 8
    # Columnes
    .byte 0, 3, 6
    .byte 1, 4, 7
    .byte 2, 5, 8
    # Diagonals
    .byte 0, 4, 8
    .byte 2, 4, 6

# Buffer per emmagatzemar la lectura del teclat de forma blindada
buffer_in:  .zero 4

msg_torn:   .string "Introdueix posició (0-8): "
msg_error:  .string "Error: Posició invàlida o ocupada.\n\n"
msg_guany:  .string "\nHi ha un guanyador!\n"
msg_empat:  .string "\nEmpat! El taulell està ple.\n"
.text
# =========================================================
# SEGMENT DE CODI
# Lògica d'execució seqüencial i subrutines
# =========================================================
main:
    la s0, tauler       # s0 manté l'adreça base del tauler
    li s1, 88           # s1 manté el torn actual ('X' = ASCII 88)

bucle_joc:
    # 1. Netejar la consola i imprimir l'estat actual
    jal ra, netejar_pantalla
    jal ra, imprimir_tauler

demanar_input:
    # 2. Sol·licitar entrada
    li a7, 4
    la a0, msg_torn
    ecall

    # 3. Lectura robusta de teclat (com a cadena per evitar excepcions)
    li a7, 8
    la a0, buffer_in
    li a1, 4            # Llegim un màxim de 4 bytes per netejar el búfer
    ecall

    # Extraiem exclusivament el primer caràcter teclejat
    la t0, buffer_in
    lbu t1, 0(t0)       # Codi ASCII del caràcter

    # 4. Sanejament matemàtic de l'entrada
    addi t0, t1, -48    # Convertim de codi ASCII a enter pur (ex: '0' -> 0)

    bltz t0, error_entrada    # Si < 0 (ex: va introduir un espai o símbol)
    li t2, 8
    bgt t0, t2, error_entrada # Si > 8 (ex: va introduir una lletra)

    # 5. Càlcul d'adreces i avaluació d'ocupació
    add t1, s0, t0      # Adreça efectiva = base (s0) + índex (t0)
    lbu t2, 0(t1)       # Carreguem el byte actual

    li t3, 95                 # ASCII 95 = '_'
    bne t2, t3, error_entrada # Si no és '_', la casella està ocupada

    # 6. Escriptura a memòria
    sb s1, 0(t1)

    # 7. Alternança de torn ('X' <-> 'O')
    li t2, 88           # 'X'
    li t3, 79           # 'O'
    beq s1, t2, canvi_a_o
    mv s1, t2
    j validacio_final
canvi_a_o:
    mv s1, t3

validacio_final:
    # 8. Condició de sortida: victòria o empat
    jal ra, comprovar_estat
    li t1, 1
    beq a0, t1, fi_guany      # Si a0 == 1, hi ha guanyador
    li t1, 2
    beq a0, t1, fi_empat      # Si a0 == 2, hi ha empat

    j bucle_joc               # Si a0 == 0, la partida continua

error_entrada:
    # Retornem al punt de petició mostrant l'error sense canviar el torn
    jal ra, netejar_pantalla
    jal ra, imprimir_tauler
    li a7, 4
    la a0, msg_error
    ecall
    j demanar_input

fi_guany:
    jal ra, netejar_pantalla
    jal ra, imprimir_tauler
    li a7, 4
    la a0, msg_guany
    ecall
    j tancament

fi_empat:
    jal ra, netejar_pantalla
    jal ra, imprimir_tauler
    li a7, 4
    la a0, msg_empat
    ecall

tancament:
    # 9. Tancament del procés
    li a7, 10
    ecall
# =========================================================
# SUBRUTINA: netejar_pantalla
# =========================================================
netejar_pantalla:
    li a7, 4
    la a0, clear_ansi
    ecall
    jr ra

# =========================================================
# SUBRUTINA: imprimir_tauler
# Descripció: Recorre els 9 bytes del vector i els imprimeix
# construint una quadrícula geomètrica de 3x3 a la terminal.
# =========================================================
imprimir_tauler:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)

    la s0, tauler

    #  ESCÀNER DE PRIMER TORN
    li t1, 0
    li s1, 1
scan_board:
    li t2, 9
    bge t1, t2, fi_scan
    add t3, s0, t1
    lbu t4, 0(t3)
    li t5, 95           # '_'
    beq t4, t5, seguent_casella
    li s1, 0            # Si hi ha peces, no és el primer torn
    j fi_scan
seguent_casella:
    addi t1, t1, 1
    j scan_board
fi_scan:

    li t1, 0            # Comptador d'impressió
bucle_print:
    add t3, s0, t1
    lbu a0, 0(t3)

    beq s1, x0, imprimir_char
    li t4, 95
    bne a0, t4, imprimir_char

    # Mode guia (primer torn): imprimeix l'índex
    addi a0, t1, 48

imprimir_char:
    li a7, 11           # Print Char
    ecall
    li a0, 32           # Imprimim espai per claredat visual
    ecall

    addi t1, t1, 1

    # Salts de línia geomètrics
    li t2, 3
    beq t1, t2, salt_linia
    li t2, 6
    beq t1, t2, salt_linia
    li t2, 9
    beq t1, t2, fi_print

    j bucle_print

salt_linia:
    li a0, 10           # Nova línia
    ecall
    j bucle_print

fi_print:
    li a0, 10
    ecall

    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jr ra
# =========================================================
# SUBRUTINA: comprovar_estat
# Retorna a0 = 0 (Joc actiu), a0 = 1 (Victòria), a0 = 2 (Empat)
# =========================================================
comprovar_estat:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)

    la s0, tauler
    la s1, win_lines
    li t0, 0            # Comptador de les 8 línies guanyadores

check_win_loop:
    li t1, 8
    bge t0, t1, check_draw  # Si hem mirat les 8 línies sense èxit, mirem empat

    # Carreguem els 3 índexs de la línia actual
    lbu t2, 0(s1)
    lbu t3, 1(s1)
    lbu t4, 2(s1)

    # Carreguem els valors del tauler per aquests índexs
    add a1, s0, t2
    lbu t5, 0(a1)       # Valor 1
    add a1, s0, t3
    lbu t6, 0(a1)       # Valor 2
    add a1, s0, t4
    lbu a2, 0(a1)       # Valor 3

# Si la primera casella està buida ('_'), aquesta línia no pot ser
# guanyadora

    li a3, 95
    beq t5, a3, next_line

    # Comparem si Valor 1 == Valor 2 i Valor 2 == Valor 3
    bne t5, t6, next_line
    bne t6, a2, next_line

    # Totes tres coincideixen i no són '_': VICTÒRIA
    li a0, 1
    j end_comprovar

next_line:
    addi s1, s1, 3      # Avancem al següent triplet d'índexs
    addi t0, t0, 1      # Incrementem el comptador de línies
    j check_win_loop

check_draw:
    # Escanegem el tauler buscant alguna casella buida ('_')
    li t0, 0            # Comptador de caselles (0-8)
draw_loop:
    li t1, 9
    bge t0, t1, is_draw # Si arribem al final sense trobar '_', és empat
    add a1, s0, t0
    lbu t2, 0(a1)
    li a3, 95
    beq t2, a3, is_active # Hem trobat una casella buida, el joc continua
    addi t0, t0, 1
    j draw_loop

is_draw:
    li a0, 2            # Retornem 2 (Empat)
    j end_comprovar

is_active:
    li a0, 0            # Retornem 0 (Actiu)

end_comprovar:
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jr ra
