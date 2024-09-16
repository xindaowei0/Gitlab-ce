// This file is needed because TSC doesn't recognise the .cjs extension, so we duplicate the
// function declaration in this .d.ts file.

declare function ensureSingleLine<T extends string>(str:T): T;

export default ensureSingleLine;