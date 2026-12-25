/// Whether goldens render like CI's baselines on [operatingSystem].
///
/// Real-font anti-aliasing differs by OS, and a tolerance wide enough to hide
/// that would also hide real regressions, so only Linux compares (why: #24).
bool rendersGoldens(String operatingSystem) => operatingSystem == 'linux';
