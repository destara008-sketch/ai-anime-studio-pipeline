import type { Principal } from "@icp-sdk/core/principal";
export interface Some<T> {
    __kind__: "Some";
    value: T;
}
export interface None {
    __kind__: "None";
}
export type Option<T> = Some<T> | None;
export interface Arc {
    id: Id;
    title: string;
    owner: Principal;
    createdAt: Timestamp;
    universeId: Id;
    summary: string;
    beats: Array<ArcBeat>;
}
export interface ArcBeat {
    title: string;
    premise: string;
    episodeNumber: bigint;
}
export interface Cell {
    value: Value;
    name: string;
}
export interface Character {
    personality: string;
    name: string;
    role: string;
}
export interface Episode {
    id: Id;
    status: EpisodeStatus;
    title: string;
    owner: Principal;
    scenes: Array<string>;
    script: string;
    createdAt: Timestamp;
    characterNotes: string;
    universeId: Id;
    summary: string;
    updatedAt: Timestamp;
    number: bigint;
}
export type Error_ = {
    __kind__: "FrontendOriginsNotConfigured";
    FrontendOriginsNotConfigured: null;
} | {
    __kind__: "MixedSsoSources";
    MixedSsoSources: {
        otherKeys: Array<string>;
        ssoKeys: Array<string>;
    };
} | {
    __kind__: "Stale";
    Stale: {
        ageNs: bigint;
    };
} | {
    __kind__: "MalformedCandid";
    MalformedCandid: null;
} | {
    __kind__: "AmbiguousAttribute";
    AmbiguousAttribute: {
        field: string;
        sources: Array<string>;
    };
} | {
    __kind__: "NoAttributes";
    NoAttributes: null;
} | {
    __kind__: "UnknownNonce";
    UnknownNonce: null;
} | {
    __kind__: "UntrustedSsoSource";
    UntrustedSsoSource: {
        domain: string;
    };
} | {
    __kind__: "MissingField";
    MissingField: string;
} | {
    __kind__: "FrontendOriginMismatch";
    FrontendOriginMismatch: {
        got: string;
        expected: Array<string>;
    };
};
export type Id = bigint;
export type Result = {
    __kind__: "ok";
    ok: bigint;
} | {
    __kind__: "err";
    err: string;
};
export type Result_1 = {
    __kind__: "ok";
    ok: null;
} | {
    __kind__: "err";
    err: Error_;
};
export interface Result__1 {
    hasMore: boolean;
    rows: Array<Array<Cell>>;
}
export type Timestamp = bigint;
export interface Universe {
    id: Id;
    powerSystem: string;
    owner: Principal;
    name: string;
    createdAt: Timestamp;
    characters: Array<Character>;
    worldRules: Array<string>;
    logline: string;
}
export type Value = {
    __kind__: "int";
    int: bigint;
} | {
    __kind__: "nat";
    nat: bigint;
} | {
    __kind__: "float";
    float: number;
} | {
    __kind__: "bool";
    bool: boolean;
} | {
    __kind__: "null";
    null: null;
} | {
    __kind__: "text";
    text: string;
};
export enum EpisodeStatus {
    scripted = "scripted",
    inProduction = "inProduction",
    complete = "complete",
    draft = "draft"
}
export enum UserRole {
    admin = "admin",
    user = "user",
    guest = "guest"
}
export interface backendInterface {
    assignCallerUserRole(user: Principal, role: UserRole): Promise<void>;
    execute(qJson: string): Promise<Result__1>;
    generateArc(): Promise<Result>;
    generateEpisode(): Promise<Result>;
    generateUniverse(seed: string): Promise<Result>;
    getApiDoc(): Promise<string>;
    getArc(): Promise<Arc | null>;
    getCallerUserRole(): Promise<UserRole>;
    getEpisode(id: bigint): Promise<Episode | null>;
    getEpisodeCount(): Promise<bigint>;
    getEpisodeStatusCounts(): Promise<Array<[EpisodeStatus, bigint]>>;
    getUniverse(): Promise<Universe | null>;
    isCallerAdmin(): Promise<boolean>;
    listEpisodes(): Promise<Array<Episode>>;
    schema(): Promise<string>;
}
