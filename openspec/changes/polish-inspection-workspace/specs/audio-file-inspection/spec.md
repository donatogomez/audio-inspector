## ADDED Requirements

### Requirement: Present a comparison with the structure of the section it sits in

Where a section presents a comparison of two files, it SHALL present it with the same structure the same
section uses for one file: the same containers, the same headings and the same rhythm.

A section SHALL NOT repeat its own name inside itself, and SHALL NOT present its comparison as a
differently-shaped surface embedded in it.

Where a section states in words what its comparison does not establish, that statement SHALL remain
present, whatever else about the section's arrangement changes.

#### Scenario: The two modes share a structure

- **WHEN** a section is presented for one file and then for two
- **THEN** the content sits in the same kind of container in both, and the section's heading appears once

#### Scenario: A section does not repeat its own name

- **WHEN** a section presents a comparison
- **THEN** the name of that section appears once in it, and no heading inside it repeats that name

#### Scenario: The refusal survives the arrangement

- **WHEN** the measurements of two files are presented
- **THEN** the statement that they establish nothing about where either file came from, how it was
  produced or which to keep is present

### Requirement: Give compared values the width their statements need

A surface SHALL give two files' values, and the statement of what comparing them established, the
width available to it rather than a reading measure intended for a single column of values.

The statement of an outcome SHALL be presented whole. It MUST NOT be truncated, clipped or abbreviated,
and a surface MUST NOT rely on a reader scrolling to discover the remainder of a reason.

Values and their outcome SHALL be aligned so that a row whose value carries additional detail does not
displace the values beside it.

#### Scenario: A long reason is readable

- **WHEN** a comparison reports that two values are not comparable, and says why
- **THEN** the whole reason is presented, and it is not cut off at any window size the application
  supports

#### Scenario: A reading measure is not applied to a comparison

- **WHEN** two files' values are presented side by side
- **THEN** the content is not capped at the width used for a single file's column of values

#### Scenario: A detailed row does not displace its neighbours

- **WHEN** one measurement carries a per-channel breakdown and another does not
- **THEN** both measurements' values remain aligned with each other
