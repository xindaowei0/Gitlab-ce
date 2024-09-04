import type Jed from 'jed';

export default Jed;
export declare function __<T extends string>(text: T): T;
export declare function s__<T extends string>(text: T): T;
export declare function s__<T extends string>(key: string, text: T): T;
export declare function n__<T1 extends string, T2 extends string>(
  singular: T1,
  plural: T2,
  n: number,
): T1 | T2;
export declare function sprintf<T extends string>(
  input: T,
  parameters?: Record<string, string | number>,
  escapeParameters?: boolean,
): T;