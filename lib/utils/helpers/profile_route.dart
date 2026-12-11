enum ProfileDestination { profile, home }

ProfileDestination profileDestination({required bool hasProfile}) {
  return hasProfile ? ProfileDestination.home : ProfileDestination.profile;
}
