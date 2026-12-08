// Programme affiché pour chaque candidat : le programme 2027 dès qu'il est
// publié et saisi (programmes2027.ts), sinon le repli 2022 (programmes2022.ts).
import { PROGRAMMES_2022 } from './programmes2022'
import { PROGRAMMES_2027 } from './programmes2027'
import type { Programme } from './programmes2022'

export const PROGRAMMES: Record<string, Programme> = { ...PROGRAMMES_2022, ...PROGRAMMES_2027 }
