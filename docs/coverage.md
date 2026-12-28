# Native coverage by subsystem

Reproduce with `make regression`. After that, `make integration` refreshes this view in `build/integration/coverage.md` using the existing paired captures. The ten original groups exclude the [extended routes](phase6.md#6i--gameplay).

## Reviewed assembly

Each module has one primary role. Shared routines count once. An entry is a unique named JSR, JSL or dispatch destination. Several entries can share a body. A live entry means the address executed at least once on any measured path. It does not prove every incoming edge.

| Subsystem | Modules | Starts | Bytes | Live starts | Live bytes | Entries | Live entries |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Army | 43 | 20,249 | 44,065 | 10,685 | 23,395 | 652 | 282 |
| CPU sound interface | 6 | 1,677 | 3,540 | 1,002 | 2,061 | 25 | 16 |
| Combat and battle interface | 71 | 37,117 | 80,404 | 15,801 | 34,341 | 1,217 | 641 |
| Combat presentation | 30 | 22,073 | 49,883 | 11,684 | 26,269 | 789 | 467 |
| Dialogue | 4 | 3,352 | 6,554 | 2,731 | 5,294 | 51 | 42 |
| Event VM | 7 | 3,579 | 8,050 | 1,421 | 3,151 | 158 | 70 |
| Field and maps | 72 | 31,061 | 67,644 | 8,497 | 18,321 | 644 | 209 |
| Interrupts | 3 | 2,926 | 7,231 | 2,344 | 5,834 | 24 | 21 |
| Menus and shops | 20 | 13,388 | 28,542 | 7,793 | 16,324 | 184 | 130 |
| Party and growth | 10 | 5,362 | 11,493 | 4,316 | 9,173 | 96 | 86 |
| Persistence | 4 | 1,588 | 3,371 | 1,529 | 3,241 | 15 | 15 |
| Scheduling and input | 5 | 1,838 | 4,108 | 826 | 1,902 | 63 | 40 |
| Startup | 5 | 949 | 2,340 | 816 | 2,007 | 27 | 27 |
| Story and presentation | 45 | 22,619 | 50,539 | 16,603 | 37,153 | 567 | 368 |
| Tournament and commander | 5 | 2,146 | 4,524 | 1,606 | 3,373 | 53 | 41 |
| Trade and shared services | 65 | 22,346 | 48,700 | 12,837 | 27,729 | 580 | 335 |
| World and atlas | 9 | 6,047 | 13,424 | 4,191 | 9,337 | 76 | 47 |
| **Total** | 404 | 198,317 | 434,412 | 104,682 | 228,905 | 5,221 | 2,837 |

The original register (see [expanded contracts](routines.md)) covers 18 routines (458 bytes). 94 section starts lack a known incoming edge under the current static model. See the integration notes for the interpretation of alternate entries and overlapping streams.

## Scenario groups

These rows overlap. Bytes refer to distinct physical instructions per group. Fixtures count only as evidence for the paths they exercise.

| Group | Live starts | Live bytes | Reviewed starts | Pending |
| --- | ---: | ---: | ---: | ---: |
| characters | 8,128 | 17,218 | 8,128 | 0 |
| combat | 15,746 | 34,138 | 15,746 | 0 |
| field | 8,434 | 18,395 | 8,434 | 0 |
| menus | 8,209 | 17,729 | 8,209 | 0 |
| opening | 17,144 | 36,609 | 17,144 | 0 |
| persistence | 5,814 | 12,428 | 5,814 | 0 |
| reach | 65,571 | 143,408 | 65,571 | 0 |
| special | 18,937 | 41,097 | 18,937 | 0 |
| story | 21,675 | 48,132 | 21,675 | 0 |
| survey | 1,290 | 2,952 | 1,290 | 0 |

## Bank ownership

Other includes VM records, names, the battle directory, header and vectors. Resources are exact Phase 5 encodings. SPC includes driver tables. Copies derive from encoded products. Opaque counts include unassigned FF runs. All sizes are in bytes.

| Bank | Starts | Live starts | CPU | Native tables | Resources | SPC | Copies | Other | Opaque |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| C0 | 28,800 | 11,447 | 64,140 | 1,088 | 0 | 0 | 0 | 80 | 228 |
| C1 | 22,293 | 11,879 | 50,472 | 3,035 | 10,752 | 0 | 0 | 0 | 1,277 |
| C2 | 29,774 | 10,577 | 64,718 | 670 | 0 | 0 | 0 | 0 | 148 |
| C3 | 28,091 | 13,824 | 61,567 | 3,421 | 15 | 0 | 0 | 0 | 533 |
| C4 | 22,538 | 12,984 | 49,100 | 2,465 | 1,454 | 0 | 0 | 0 | 12,517 |
| C5 | 27,622 | 19,587 | 59,960 | 1,578 | 303 | 0 | 0 | 0 | 3,695 |
| C6 | 1,547 | 935 | 3,221 | 32 | 7,747 | 7,542 | 0 | 0 | 46,994 |
| C7 | 0 | 0 | 0 | 0 | 40 | 0 | 0 | 0 | 65,496 |
| C8 | 0 | 0 | 0 | 0 | 36 | 0 | 0 | 0 | 65,500 |
| C9 | 0 | 0 | 0 | 0 | 28 | 0 | 0 | 0 | 65,508 |
| CA | 0 | 0 | 0 | 0 | 38 | 0 | 0 | 0 | 65,498 |
| CB | 0 | 0 | 0 | 0 | 66 | 0 | 0 | 0 | 65,470 |
| CC | 0 | 0 | 0 | 0 | 130 | 0 | 0 | 0 | 65,406 |
| CD | 0 | 0 | 0 | 0 | 64,440 | 0 | 1,088 | 0 | 8 |
| CE | 0 | 0 | 0 | 0 | 65,441 | 0 | 0 | 0 | 95 |
| CF | 0 | 0 | 0 | 0 | 65,532 | 0 | 0 | 0 | 4 |
| D0 | 0 | 0 | 0 | 0 | 64,490 | 0 | 0 | 0 | 1,046 |
| D1 | 0 | 0 | 0 | 0 | 65,532 | 0 | 0 | 0 | 4 |
| D2 | 0 | 0 | 0 | 0 | 65,501 | 0 | 0 | 0 | 35 |
| D3 | 0 | 0 | 0 | 0 | 64,793 | 0 | 0 | 0 | 743 |
| D4 | 0 | 0 | 0 | 0 | 65,521 | 0 | 0 | 0 | 15 |
| D5 | 0 | 0 | 0 | 0 | 65,531 | 0 | 0 | 0 | 5 |
| D6 | 0 | 0 | 0 | 0 | 41,826 | 0 | 16,384 | 0 | 7,326 |
| D7 | 0 | 0 | 0 | 1,180 | 57,003 | 0 | 0 | 0 | 7,353 |
| D8 | 0 | 0 | 0 | 0 | 59,754 | 0 | 0 | 0 | 5,782 |
| D9 | 0 | 0 | 0 | 0 | 59,021 | 0 | 0 | 0 | 6,515 |
| DA | 0 | 0 | 0 | 0 | 65,248 | 0 | 256 | 0 | 32 |
| DB | 0 | 0 | 0 | 0 | 65,248 | 0 | 224 | 0 | 64 |
| DC | 0 | 0 | 0 | 0 | 65,248 | 0 | 224 | 0 | 64 |
| DD | 0 | 0 | 0 | 0 | 65,344 | 0 | 96 | 0 | 96 |
| DE | 0 | 0 | 0 | 0 | 65,504 | 0 | 0 | 0 | 32 |
| DF | 0 | 0 | 0 | 0 | 65,184 | 0 | 64 | 0 | 288 |
| E0 | 0 | 0 | 0 | 0 | 63,776 | 0 | 0 | 0 | 1,760 |
| E1 | 0 | 0 | 0 | 0 | 53,029 | 0 | 32 | 0 | 12,475 |
| E2 | 0 | 0 | 0 | 0 | 60,833 | 0 | 0 | 0 | 4,703 |
| E3 | 0 | 0 | 0 | 0 | 62,547 | 0 | 0 | 0 | 2,989 |
| E4 | 0 | 0 | 0 | 0 | 65,330 | 0 | 0 | 0 | 206 |
| E5 | 0 | 0 | 0 | 0 | 64,733 | 0 | 0 | 0 | 803 |
| E6 | 0 | 0 | 0 | 0 | 57,275 | 0 | 0 | 0 | 8,261 |
| E7 | 0 | 0 | 0 | 0 | 64,992 | 0 | 0 | 0 | 544 |
| E8 | 0 | 0 | 0 | 0 | 64,901 | 0 | 0 | 0 | 635 |
| E9 | 0 | 0 | 0 | 0 | 64,900 | 0 | 0 | 0 | 636 |
| EA | 6,861 | 6,520 | 15,304 | 20 | 42,277 | 0 | 395 | 0 | 7,540 |
| EB | 947 | 901 | 2,282 | 0 | 58,789 | 0 | 0 | 0 | 4,465 |
| EC | 0 | 0 | 0 | 0 | 65,536 | 0 | 0 | 0 | 0 |
| ED | 0 | 0 | 0 | 0 | 37,023 | 0 | 0 | 0 | 28,513 |
| EE | 0 | 0 | 0 | 0 | 57,344 | 0 | 0 | 0 | 8,192 |
| EF | 547 | 0 | 1,205 | 2,955 | 45,796 | 0 | 0 | 0 | 15,580 |
| F0 | 0 | 0 | 0 | 0 | 65,535 | 0 | 0 | 0 | 1 |
| F1 | 0 | 0 | 0 | 0 | 65,536 | 0 | 0 | 0 | 0 |
| F2 | 0 | 0 | 0 | 0 | 65,536 | 0 | 0 | 0 | 0 |
| F3 | 0 | 0 | 0 | 0 | 65,536 | 0 | 0 | 0 | 0 |
| F4 | 0 | 0 | 0 | 0 | 65,536 | 0 | 0 | 0 | 0 |
| F5 | 0 | 0 | 0 | 0 | 65,512 | 0 | 0 | 0 | 24 |
| F6 | 0 | 0 | 0 | 0 | 65,533 | 0 | 0 | 0 | 3 |
| F7 | 0 | 0 | 0 | 0 | 65,303 | 0 | 0 | 0 | 233 |
| F8 | 0 | 0 | 0 | 1,792 | 63,555 | 0 | 0 | 0 | 189 |
| F9 | 0 | 0 | 0 | 274 | 61,854 | 0 | 0 | 0 | 3,408 |
| FA | 0 | 0 | 0 | 0 | 36,772 | 0 | 0 | 22,487 | 6,277 |
| FB | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 65,529 | 7 |
| FC | 0 | 0 | 0 | 0 | 4,347 | 0 | 0 | 57,385 | 3,804 |
| FD | 0 | 0 | 0 | 0 | 47,750 | 0 | 0 | 2,318 | 15,468 |
| FE | 9,338 | 6,484 | 20,002 | 4,795 | 37,223 | 0 | 0 | 0 | 3,516 |
| FF | 19,959 | 9,544 | 42,441 | 1,589 | 12,703 | 0 | 0 | 0 | 8,803 |
