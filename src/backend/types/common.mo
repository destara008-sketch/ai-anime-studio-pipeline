/// Cross-cutting shared types used across the studio domains.
module {
  /// A timestamp in nanoseconds since the Unix epoch (signed, as returned by
  /// `Time.now()`). Used for `createdAt` / `updatedAt` on every record.
  public type Timestamp = Int;

  /// A stable numeric identifier for a stored record (universe, arc, episode).
  public type Id = Nat;
};
