// The admin API of Supabase Auth for the second factor (spec 010, research
// R3): list and delete the TOTP factors of an account, with the service
// role. Used by second-step (recover, admin-reset) and account-cleanup.
// Never logs: it answers only a short code.

/** The project URL and the service role (SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY). */
export interface ProjectConfig {
  url: string;
  serviceRoleKey: string;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** The code of a refused call of the Auth API. */
export function authErrorCode(status: number): string {
  if (status === 401 || status === 403) {
    return "auth_auth";
  }
  if (status === 429) {
    return "auth_429";
  }
  if (status >= 500) {
    return "auth_5xx";
  }
  return `auth_${status}`;
}

/**
 * Deletes every factor of the account: undefined when none is left (an
 * account Auth no longer has counts as done, and so does a factor already
 * gone), or the code of the first failure. Running it twice is harmless.
 */
export async function deleteAllFactors(
  userId: string,
  project: ProjectConfig,
  fetchImpl: typeof fetch,
): Promise<string | undefined> {
  if (!UUID.test(userId)) {
    return "invalid_user";
  }
  const base = `${project.url.replace(/\/+$/, "")}/auth/v1/admin/users/${userId}/factors`;
  const headers = {
    Authorization: `Bearer ${project.serviceRoleKey}`,
    apikey: project.serviceRoleKey,
  };
  let listed: Response;
  try {
    listed = await fetchImpl(base, { headers, signal: AbortSignal.timeout(10_000) });
  } catch {
    return "auth_network";
  }
  if (listed.status === 404) {
    await listed.body?.cancel();
    return undefined;
  }
  if (!listed.ok) {
    await listed.body?.cancel();
    return authErrorCode(listed.status);
  }
  let ids: string[];
  try {
    const body = await listed.json() as unknown;
    // The API answers the list; a wrapper answers {factors: [...]}.
    const list = Array.isArray(body) ? body : (body as { factors?: unknown })?.factors;
    if (!Array.isArray(list)) {
      return "auth_unexpected";
    }
    ids = list.map((f) => (f as { id?: unknown })?.id).filter((id): id is string =>
      typeof id === "string" && UUID.test(id)
    );
    if (ids.length !== list.length) {
      return "auth_unexpected";
    }
  } catch {
    return "auth_unexpected";
  }
  for (const id of ids) {
    let deleted: Response;
    try {
      deleted = await fetchImpl(`${base}/${id}`, {
        method: "DELETE",
        headers,
        signal: AbortSignal.timeout(10_000),
      });
    } catch {
      return "auth_network";
    }
    await deleted.body?.cancel();
    if (!deleted.ok && deleted.status !== 404) {
      return authErrorCode(deleted.status);
    }
  }
  return undefined;
}
