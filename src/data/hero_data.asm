; Service 05. Each keyboard row has eleven positions.
.DEFINE SkipHeroKey $FF

; Japanese page one
.BANK 5 SLOT 0
.ORG $85C9
.SECTION "HeroFirstKeys" FORCE
HeroFirstKeys:
    .DB 0, 1, 2, 3, 4, SkipHeroKey, 43, SkipHeroKey, 44, SkipHeroKey, SkipHeroKey
    .DB 5, 6, 7, 8, 9, SkipHeroKey, 45, 46, 47, 48, SkipHeroKey
    .DB 10, 11, 12, 13, 14, SkipHeroKey, 49, 50, 51, 52, 53
    .DB 15, 16, 17, 18, 19, SkipHeroKey, 54, 55, 56, 57, 58
    .DB 20, 21, 22, 23, 24, SkipHeroKey, 59, 60, 61, 62, 63
    .DB 25, 26, 27, 28, 29, SkipHeroKey, 64, 65, 66, 67, 68
    .DB 30, 31, 32, 33, 34, SkipHeroKey, 69, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey
    .DB 35, SkipHeroKey, 36, SkipHeroKey, 37, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey
    .DB 38, 39, 40, 41, 42, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey, SkipHeroKey
HeroFirstKeysEnd:
.ENDS

; Japanese page two
.BANK 5 SLOT 0
.ORG $862C
.SECTION "HeroSecondKeys" FORCE
HeroSecondKeys:
    .DB 0, 1, 2, 3, 4, SkipHeroKey, 43, SkipHeroKey, 44, SkipHeroKey, SkipHeroKey
    .DB 5, 6, 7, 8, 9, SkipHeroKey, 45, 46, 47, 48, 49
    .DB 10, 11, 12, 13, 14, SkipHeroKey, 50, 51, 52, 53, SkipHeroKey
    .DB 15, 16, 17, 18, 19, SkipHeroKey, 54, 55, 56, 57, 58
    .DB 20, 21, 22, 23, 24, SkipHeroKey, 59, 60, 61, 62, 63
    .DB 25, 26, 27, 28, 29, SkipHeroKey, 64, 65, 66, 67, 68
    .DB 30, 31, 32, 33, 34, SkipHeroKey, 69, 70, 71, 72, 73
    .DB 35, SkipHeroKey, 36, SkipHeroKey, 37, SkipHeroKey, 74, 75, 76, 77, 78
    .DB 38, 39, 40, 41, 42, SkipHeroKey, 80, SkipHeroKey, 79, SkipHeroKey, SkipHeroKey
HeroSecondKeysEnd:
.ENDS

; Sprite type, member ID, label and title index
.BANK 62 SLOT 0
.ORG $961B
.SECTION "HeroRoster" FORCE
HeroRoster:
    .DB 1, 0, 20, 0 ; Julian
    .DB 3, 3, 22, 0 ; Thomas
    .DB 2, 5, 27, 2 ; Mikhail
    .DB 6, 4, 33, 1 ; Khalid
    .DB 5, 2, 16, 0 ; Sarah
    .DB 4, 1, 20, 0 ; Ellen
    .DB 0, 6, 19, 3 ; Monika
    .DB 108, 7, 24, 4 ; Katarina
HeroRosterEnd:
.ENDS

; Specialty, trait byte, acceptable flag mask, school
.BANK 62 SLOT 0
.ORG $96EE
.SECTION "HeroSchools" FORCE
HeroSchools:
    .DB 8, 0, 192, 0
    .DB 8, 1, 192, 1
    .DB 8, 2, 128, 4
    .DB 8, 2, 64, 5
    .DB 8, 3, 192, 2
    .DB 8, 4, 192, 3
HeroSchoolsEnd:
.ENDS

; Level index and second equipment slot
.BANK 62 SLOT 0
.ORG $9706
.SECTION "HeroSpecialties" FORCE
HeroSpecialties:
    .DB 0, 9
    .DB 0, 20
    .DB 1, 31
    .DB 1, 38
    .DB 2, 49
    .DB 2, 57
    .DB 3, 68
    .DB 4, 0
    .DB 11, 0
HeroSpecialtiesEnd:
.ENDS

; Motion kind minus one, called through the pointer at 067B (D=0600).
.BANK 42 SLOT 0
.ORG $8630
.SECTION "SceneMotionHandlers" FORCE
SceneMotionHandlers:
    .DW RaiseSceneParticle, DriftSceneLeft, DriftSceneRight
    .DW RaiseSceneRight, RaiseSceneLeft, RaiseSceneMarker
SceneMotionHandlersEnd:
.ENDS
