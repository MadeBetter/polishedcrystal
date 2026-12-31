---
name: assembly-optimization
description: Review Polished Crystal RGBDS assembly for optimization and correctness. Use when writing, editing, reviewing or committing .asm code or macros, or diagnosing CI Optimize failures.
---

# Assembly optimization

Read [CONTRIBUTING.md](../../../CONTRIBUTING.md) and consult the relevant sections of
the [pret/pokecrystal optimization wiki](https://github.com/pret/pokecrystal/wiki/Optimizing-assembly-code).
If the wiki is unavailable, report that limitation and use the local checklist and
[Optimize patterns](../../../utils/optimize.py).

## Review each changed routine

- Trace callers, live registers and flags, stack balance and bank switches.
  Remove redundant saves only when callers can spare the registers. Check
  timing-sensitive code and memory-mapped I/O before changing instruction order.
- Use `jmp` for absolute jumps except `jp hl`. The macro in `macros/asserts.asm`
  warns in DEBUG builds when a short jump fits. Use `jr` only when range is
  reliable within the same SECTION. Keep `jmp` across sections.
- Check for conditional returns, jumps to jumps, tail calls and fallthroughs.
  For example, a jump on zero over a return can become `ret nz`.
- Consider `add a` for `sla a` when half-carry is unused. Check zero
  and carry before changing rotates or replacing loads with arithmetic. Use
  `ld a, [hli]` or `[hld]` only if overwriting A and advancing HL are safe.
- Preserve save-backed RAM offsets. Document unavoidable shifts and the
  required save patch in the PR description.

## Before committing assembly

1. From the repository root, inspect `git diff --cached -- '*.asm'` and any
   unstaged edits. Review affected callers and macros even outside that diff.
2. Run `python3 utils/optimize.py --github-actions` across the whole repository.
   Require exit 0 and zero findings. For a genuine false positive, explain the
   live register, flag or timing constraint in a narrow `; no-optimize <pattern> (reason)`
   comment on the matching instruction. Recheck after edits.
3. Run `git diff --cached --check`. For changed instructions, build Standard
   and Faithful with separate object files or run `make tidy` between builds in
   a temporary copy. Exercise affected paths and report any unverified behavior.
4. Confirm the staged version is the version tested. Stop if a required check
   fails and report the blocker. Include results in the handoff.
