# NotePyrite User Flows

## US-1 — Create note quickly

```mermaid
flowchart TD
    A([Start: Home]) --> B[Tap New note]
    B --> C[Create Note screen]
    C --> D[Type title and text]
    D --> E[Tap Save]
    E --> F{Both fields empty?}
    F -- Yes --> G[Show "Please write something."]
    G --> C
    F -- No --> H{Title > 50 chars?}
    H -- Yes --> I[Show "Title is too long (max 50 characters)"]
    I --> C
    H -- No --> J{Duplicate title+text?}
    J -- Yes --> K[Show "This note already exists." / Open existing note]
    K --> C
    J -- No --> L[Save note]
    L --> M[Show note in list]
    M --> N([End])
```

## US-2 — Edit note

```mermaid
flowchart TD
    A([Start: Home]) --> B[Tap note Edit]
    B --> C[Edit Note screen with existing content]
    C --> D[Change text/title]
    D --> E{Leave without saving?}
    E -- Yes --> F[Show "Save changes?"]
    F -- Save --> G[Validate and save]
    F -- Discard --> H[Return to Home]
    F -- Cancel --> C
    E -- No --> G
    G --> I{Duplicate with another note?}
    I -- Yes --> J[Show duplicate message]
    J --> C
    I -- No --> K[Update note, keep id/createdAt]
    K --> H
    H --> L([End])
```

## US-3 — Delete note

```mermaid
flowchart TD
    A([Start: Home]) --> B[Tap Delete on note]
    B --> C[Show delete confirmation]
    C --> D{User confirms?}
    D -- Cancel --> E[Note stays in list]
    D -- Confirm --> F[Delete note and recalculate streak]
    F --> G[Updated list shown]
    E --> H([End])
    G --> H
```

## US-4 — Daily reminder

```mermaid
flowchart TD
    A([Start: App open]) --> B{Reminder on and time reached?}
    B -- No --> C[No reminder shown]
    B -- Yes --> D{Already wrote 5+ words today?}
    D -- Yes --> C
    D -- No --> E[Show reminder banner/message]
    E --> F{Tap Write now?}
    F -- Dismiss --> C
    F -- Write now --> G[Open new empty note]
    G --> H[Save note]
    H --> I([End])
    C --> I
```

## US-5 — Search notes

```mermaid
flowchart TD
    A([Start: Home]) --> B[Type in search box]
    B --> C{Query empty?}
    C -- Yes --> D[Show all notes]
    C -- No --> E{Any title/text match?}
    E -- Yes --> F[Show matching notes]
    E -- No --> G[Show "No notes found"]
    D --> H([End])
    F --> H
    G --> H
```

## US-6 — Writing streak

```mermaid
flowchart TD
    A([Start: Home/Habits]) --> B[Load notes]
    B --> C[Calculate streak for today]
    C --> D{Wrote 5+ words today?}
    D -- Yes --> E[Count today + previous consecutive days]
    D -- No --> F{Wrote yesterday?}
    F -- Yes --> G[Keep yesterday streak visible]
    F -- No --> H[Current streak = 0]
    E --> I[Update best if needed]
    G --> I
    H --> I
    I --> J[Display current and best streak]
    J --> K([End])
```

## US-7 — Prevent duplicate notes

```mermaid
flowchart TD
    A([Start: Save create/edit]) --> B[Validate input]
    B --> C{Title > 50 chars?}
    C -- Yes --> D[Show title too long]
    D --> E([End: not saved])
    C -- No --> F{Same title+text as another note? ignore spaces/case}
    F -- No --> G[Save note]
    G --> H([End: saved])
    F -- Yes --> I[Show "This note already exists." + Open existing note]
    I --> J{Open existing?}
    J -- Yes --> K[Open existing note]
    J -- No --> E
    K --> H
```
