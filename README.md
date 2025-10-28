# Project 5 - *Trivia App*

Submitted by: **Sehr Abrar**

**Trivia App** is a SwiftUI-based trivia game that fetches questions from the Open Trivia Database API, allowing users to customize category, difficulty, type, and number of questions, select answers, and view their final score.

Time spent: **3** hours spent in total

## Required Features

The following **required** functionality is completed:

- [x] App launches to an options screen for customizing the game:
  - Users can select the number of questions, category, difficulty, and question type (Multiple Choice or True/False).
- [x] Users can start the game by tapping a button:
  - Questions are presented in a scrollable view, with answer options displayed clearly.
- [x] Users can select answers for each question:
  - Tapping an option marks it as selected without re-randomizing the answers.
- [x] Users can submit answers to view their score:
  - Upon submitting, the app calculates and displays the number of correct answers.
- [x] Back button allows users to return to the options screen:
  - Users can modify selections and restart the game.

The following **optional** features are implemented:

- [x] Questions are numbered to indicate progress:
  - Each question displays its position out of the total (e.g., Question 2 of 5).
- [x] Clean UI with scrollable question layout:
  - Uses `ScrollView` and styled answer buttons for readability and usability.
- [x] HTML entities are safely decoded for display:
  - Ensures special characters in questions and answers render correctly (e.g., `&quot;` → `"`).

## Video Walkthrough

[YouTube Walkthrough](https://youtube.com/shorts/DGa6HuqVE3U?feature=share)

## License

    Copyright [2025] [Sehr Abrar]

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0
