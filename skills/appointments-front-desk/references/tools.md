# Spots Appointments tools

Tools that work in a place take `place_id` only when the person works in more than one. Tools that take an `appointment_id` or a `customer_id` know the place from it. Reading tools take `language` (`he` or `en`).

## The place and its setup

| Tool | Use it to |
| --- | --- |
| `list_places` | See where you can work: accounts, your role in each, and places with their ids, requests waiting and unread conversations. `search` finds one by name. |
| `get_setup` | Read one place: details, `today` and `time_now`, `opening_hours` (by day: `sun` … `sat`, each a list of `"HH:mm-HH:mm"`), `booking_rules` (with `deposit`, `customers_pay_online`, `waiting_list` and `staff_set_their_own_week`), `automatic_messages`, `booking_questions` (id, text, `must_answer`), `rooms_and_equipment` (id, `kind`, `quantity`), `professions` (the fields of work: id, name), `services` (id, length, `profession`, `setting_time`, `package_of`, `places` when it is a class, the rooms it `needs`, `booked_as_a_room`, `at_customer`, `travel_minutes`, `customers_can_repeat_weekly`, pause after, price, `by_staff` where it costs or takes something else with someone, active), `staff` (id, the `services` and `professions` they do, their hours, `customers_can_pick`, `is_room`, `is_you`) and `web_page`. |
| `update_place` | Owner. Change `opening_hours` (days left out stay), `kind` (from `list_business_types`), `address`, `phone`, `booking_questions` (`[{id, text: {en, he}, must_answer}]`, the whole list, at most 6; `[]` asks nothing), and the booking rules: `staff_set_their_own_week`, `slot_minutes`, `min_notice_minutes`, `max_days_ahead`, `cancel_hours`, `auto_confirm`, `request_hours` (how long a request holds its time without an answer; default 24, 0 holds it until the visit), `reminder_hours`, `deposit` (`{amount, from_customers_who_did_not_come_before, for_visits_of_minutes_or_longer?}` or `null`), `customers_pay_online` (default on; simulated, nobody is charged), `waiting_list` (`{when_a_time_frees_up: one_at_a_time | tell_everyone | nothing, minutes_to_answer?}`: 10, 15, 30, 60, 120 or 240), and the messages the place sends by itself: `welcome_new_customer`, `reply_when_closed`, `invite_back_when_due`, `thanks_after_visit`, `tell_when_pass_ends` (a membership or pack is about to end or renew, or its last session was used). |
| `list_business_types` | The types of business by category, each with how it usually books and its usual services. `search` narrows. Gives the `kind` for `update_place` and `add_usual_setup`. |
| `add_usual_setup` | Owner. Adds the services, rooms, equipment and booking questions usual for the place's type, or for `kind` (which becomes its type). Changes nothing that is there. Its prices are only a start: have the user check them. |
| `save_room` | Owner. Adds a room or a piece of equipment, or changes one with `room_id`: `name`, `kind` (`room` or `equipment`), `quantity` (how many can be in use at once), `active`. Then name it in `room_ids` of the services that need it. |
| `remove_room` | Owner. By `room_id`. Services no longer need it; what is booked stays. |
| `set_professions` | Owner. The whole list of the place's fields of work: `professions: [{id, name: {en, he}}]`. One left out is taken off its services and staff. `[]` for none. |
| `add_service` | Owner. `name` (`{en, he}`), `duration_minutes`, `price`; optional `group`, `description`, `pause_after_minutes`, `active`, `profession_id`, `setting_time` (`{after_minutes, minutes}`: the customer waits and the staff member is free), `includes` (service ids: makes it a package, with its own price and the length of its parts), `places` (more than 1 makes it a class), `room_ids` (what it holds while it runs), `booked_as_a_room`, `at_customer` with `travel_minutes`, `customers_can_repeat_weekly`, `by_staff` (`[{staff_id, price?, duration_minutes?}]`: another price or length with some staff members; not for a package, and only a price for a class). |
| `update_service` | Owner. Only what you give changes. `active: false` stops offering it. `profession_id: null` and `setting_time: null` clear; `includes: []` makes a package a plain service again; `places: 1` makes a class one customer at a time; `room_ids` is the whole list, `[]` for none; `by_staff` is the whole list, `[]` makes it the same with everyone. |
| `remove_service` | Owner. For good; booked appointments keep it. |
| `add_staff` | Owner. `name`; optional `title`, `service_ids`, `profession_ids` (they do every service of these fields of work) or `does_all_services`, `customers_can_pick`, `color`, `is_room` (not a person: a room customers book by itself). Starts on the opening hours. |
| `update_staff` | Owner. Only what you give changes. `active: false` for someone who left. |
| `remove_staff` | Owner. Only someone who was never booked. |
| `update_web_page` | Owner. The public page's words: `tagline`, `about`, `highlights` (whole list, at most 8), `instagram`, `website`, `show_prices`. |
| `add_photo`, `remove_photo` | Owner. A photo by https link: `where` is the place's gallery (`cover: true` puts it first), a staff member's work or own picture, or a service's picture. Files are uploaded in the app only. |

## The day

| Tool | Use it to |
| --- | --- |
| `get_today` | Start the day. `board`: each staff member's `state`, `now_with`, `next`, `free_from`, `visits`, `left`. `visits_today` in order, each with a `state`: `upcoming`, `late`, `arrived`, `in_progress`, `to_close`, `done`, `did_not_come`. Also `requests_to_answer`, `visits_to_close_from_earlier_days`, `deposits_to_settle` (cancelled visits whose paid deposit nobody settled), the memberships and packs that were asked for, are owed or end soon, `customers_who_wrote`, `follow_ups`, `free_time_left`, `waiting_for_a_time_today` (with `kept_for_them`), `forms_to_sign` (what the next visits still miss), `due_for_a_visit`, `classes_today` and `numbers`. |
| `mark_arrived` | The customer walked in (a BOOKED appointment of today). `arrived: false` takes it back. Changes nothing else. |
| `mark_coming` | The customer said they are coming to a BOOKED visit that is still ahead. `coming: false` takes it back. Nothing is sent; a new time clears it. |
| `find_customer_visits` | `search` a name or a phone number: the matching customers with their visits ahead and their last one. The answer to "when is … coming?". |

## The calendar

| Tool | Use it to |
| --- | --- |
| `get_calendar` | See days `from` … `to` (default today, at most 31): for each staff member `works` (the hours that day, after time off and extra hours), `time_off` and `extra_hours` with ids, and `appointments` in order (a visit that passes between people is under each of them, with its `lines`), and `classes` with places booked and left. `staff_id` narrows; `include_cancelled` adds cancelled ones. Also `waiting_for_the_place`, and `kept_for_waiting_list`: times kept for a customer on the waiting list, busy until they answer. |
| `find_free_times` | Start times at which the whole visit of `service_ids` fits, for `staff_id` (on every line they do), `staff_ids` (who each line is with) or anyone who does them; `visit.lines` shows the lines and each day's `staff` is who the visit starts with; `from` a day for `days` (default 3, at most 14). `free` is a list of ranges on the grid: `"09:00-11:30"` is every `every_minutes` step in it, `"13:15"` one time. For a class each day has `classes` instead: `class_id`, `start_time`, `staff`, `places_left`. `appointment_id` when moving one (`service_ids` may then be left out). For several people, `others` (and `in_a_row`): only times at which all of them fit; `everyone: true` with `appointment_id` for all who were booked together. |
| `set_working_hours` | A staff member's usual week (staff their own, unless `staff_set_their_own_week` is off; anyone else's a manager): `follows_opening_hours: true`, or `hours` by day (days left out stay). |
| `plan_absence` | Someone is sick or away: what is booked in that time, who could take each (`can_take`, best first) and what is `suggested` (`hand_over`, `cancel`, `leave`). `date`, optional `staff_id` (left out: the whole place), `to_date`, `start_time`, `end_time`. Changes nothing. |
| `cover_absence` | Carry the plan out in one step: writes the time off, and per `decisions` (`[{id, action, staff_id?}]`) hands over, cancels or leaves each. `rest` for everything else: `suggested`, `cancel`, or `leave` (default). Optional `note`, `notify`. Show the user the plan first: cancelling cannot be taken back in one step. |
| `add_time_off` | Close a `date` (or `date` … `to_date`) for `staff_id`, or for the whole place when left out. Whole day, or `start_time` + `end_time`. Returns `change_ids` and `still_booked`: appointments inside it, which stay booked. Classes inside it are under `classes_still_on`. |
| `add_extra_hours` | Open `start_time` … `end_time` on a date outside the usual week. |
| `remove_schedule_change` | Undo one time off or extra hours entry by `change_id`. |

## Classes

A class is a service with `places`, put on the calendar at a time. Each person in it has an appointment of their own. Staff change their own classes; anyone else's need a manager.

| Tool | Use it to |
| --- | --- |
| `list_classes` | See the classes `from` … `to` (default the next 7 days, at most 31): what, when, who gives it, `places`, `booked`, `left`. `include_cancelled` adds cancelled ones. |
| `get_class` | See who is in one: each person's `appointment_id`, status, `arrived`, `paid`, `answers`. |
| `add_class` | Put one on the calendar: `service_id`, `staff_id`, `date`, `start_time`; optional `places`, `duration_minutes`, `note`. `weekdays` and `until` together repeat it every week. Returns `class_ids` and `skipped`. `force` only on the user's word. |
| `change_class` | Change `date`, `start_time`, `duration_minutes`, `staff_id`, `places` or `note`. Everyone in it moves with it and is told, unless `notify` is false. `following: true` makes the same change in the later ones of its series; a new date moves each by as many days, and one that does not fit stays (`skipped`). |
| `cancel_class` | Cancel it and every appointment in it; each person is told, unless `notify` is false. `following: true` for the later ones too. Cannot be taken back: ask first. |

To put someone in a class: `book_appointment` with its service, date and start time.

## Appointments

| Tool | Notes |
| --- | --- |
| `list_appointments` | A page at a time, by `from`, `to`, `staff_id`, `customer_id`, `status`. `waiting: true` returns `requests_to_answer` and `visits_to_close` instead. Pass `next_cursor` back as `cursor`. |
| `plan_visit` | How a visit would be placed at one `date` and `start_time`, without booking: `lines` (service, staff, from–to, `setting_minutes`), `staff_ids` to pass on, `fits`, and the `rule` in the way when it does not. `customer_id` tries their usual person first; `appointment_id` when moving one. With `others` (and `in_a_row`) also where each of them would be, and `price_for_everyone`. |
| `get_appointment` | One appointment in full, its `lines` (service, staff, `start_time`, `end_time`, `setting_time`), `arrived_at`, `covered_by` (the membership or pack that covers it) and `left_to_pay`, its `deposit`, `visit_is_for` (someone the customer books for), `group_id` and `booked_together_with`, `forms` (to sign, and where each stands), `payment_link_sent`, its customer (with `free_text`) and whether the customer can still change it alone. |
| `book_appointment` | `customer_id` or `customer` `{name, phone, language?}`; `service_ids`, `date`, `start_time`. Optional `staff_id` (the person asked for: every line they do; left out, whoever is free), `staff_ids` (one per line, `null` for whoever is free), `duration_minutes`, `price`, `note`, `address` (for `at_customer`), `answers` (`[{id, text}]` to the `booking_questions`), `repeat` (`{times, every_weeks?}`: a series, one person at a time), `for` (`{id}` from `books_for` in `get_customer`, or a new `{name}`: who the visit is for when it is not the customer), `others` (up to 7 more people, each `{for?, service_ids, staff_id?, price?, answers?}`, booked all or none), `in_a_row` (one after the other instead of all at once), `pass_id` (which membership or pack covers it; left out, the best one that fits; `null` for none), `notify` (default true), `force`. Returns the appointment, `customer_told`, `series_dates` and `skipped` for a series, and `warnings` when forced. |
| `reschedule_appointment` | Any of `date`, `start_time`, `staff_id`, `staff_ids`, `service_ids`, `duration_minutes`, `price`, `address`; `force`, `notify`. `everyone: true` moves all who were booked together (`date` and `start_time` only). `following: true` also moves every later visit of its series by as many days (time and staff only); those that do not fit come back under `stayed`. REQUESTED or BOOKED only. `no_longer_covered` says when its membership or pack does not cover it any more. |
| `cancel_appointment` | `reason` (internal), `notify`, `following: true` for every later visit of its series too, `everyone: true` for all who were booked together. `deposit` (`KEPT` or `RETURNED`) when one was paid; left out, it waits for `settle_deposit`. `count_session: true` keeps the session of a membership or pack used; by default it goes back. REQUESTED or BOOKED only. |
| `confirm_request` | REQUESTED → BOOKED; the customer gets the confirmation. |
| `decline_request` | REQUESTED → CANCELLED; the customer is offered another time. `deposit` (`KEPT` or `RETURNED`) when one was paid. A request nobody answers ends by itself after `request_hours`, never one with a paid deposit. |
| `take_deposit` | Records that the customer paid the deposit their own booking needed (`method`). For people booked together, the deposits of all of them. The request is then confirmed with `confirm_request`. |
| `request_payment` | Sends the customer a link to pay online: `appointment_id` (its deposit when still owed, else what is left of the price) or `pass_id`. Simulated: nobody is charged. What they pay is recorded with the method ONLINE. Needs `customers_pay_online`. |
| `settle_deposit` | What became of a paid deposit when the visit did not happen (CANCELLED or NO_SHOW): `how` `KEPT` or `RETURNED`. A record, except that the part paid online (`of_which_paid_online`) goes back to the card (simulated), the customer is told, and that cannot be taken back. Otherwise it can be said again. Ask the user first. |
| `complete_appointment` | BOOKED → DONE, on its day or later. `amount` taken now (default `left_to_pay`: the price less a paid deposit and what a membership or pack covers; 0 for nothing taken), `method` CASH, CARD, TRANSFER or OTHER, `everyone: true` to close all who were booked together (`amount` is then for all of them), `pass_id` to use another membership or pack now, `null` for none. |
| `mark_no_show` | BOOKED → NO_SHOW, once the start time has passed. A paid deposit is kept (`settle_deposit` can give it back) and a covered session stays used (`return_session` gives it back). |
| `reopen_appointment` | DONE, NO_SHOW or CANCELLED → BOOKED; a recorded payment is removed. `force` when the time no longer fits. |
| `set_appointment_note` | The team's note; empty removes it. |
| `set_visit_details` | The `address` of a visit at the customer, or the customer's `answers`, when they were not given at booking. The address is remembered for their next visit. |

## Customers

| Tool | Notes |
| --- | --- |
| `list_customers` | A page at a time. `search` by name, phone (any form) or email; `upcoming: true` for those with a visit ahead; `due: true` for those whose usual gap between visits has passed with nothing booked. Each: next and last visit, visits, `did_not_come`, `spent`, unread messages. |
| `get_customer` | Details, `notes`, `usual_staff`, `their_people` (every staff member they came to: visits, last visit, what for), `usual_staff_id`, `usual_services`, `book_again` (the last visit's `service_ids` and `staff_ids`, and `for`, ready for `book_appointment`), `books_for` (the people they book for: id, name, team note), `forms` (signed or still to sign), numbers, `memberships_and_packs` (what they hold, what is left, until when, what is owed), flags and follow-up, `team_comments`, `photos`, `free_text`, `their_page_path` and their appointments, newest first. |
| `create_customer` | `name`, `phone`; optional `email`, `language`, `notes`. One per phone number. |
| `update_customer` | Any of the same, and `usual_staff_id` (`null` clears), `flags` (`vip`, `late`, `sensitive`; the whole set), `follow_up` (`{by_date, what}`, shows in `get_today`; `null` when done), `books_for` (the whole list, `[{id?, name, team_note?}]`, at most 20: keep the id of everyone who stays). `notes` replaces the whole note. |
| `add_customer_comment`, `remove_customer_comment` | A comment on the customer's card, for the team only. |
| `add_customer_photo`, `remove_customer_photo` | A photo on the card by https link (before and after, a colour). Team only. |

## Memberships and session packs

A session pack is a number of sessions paid ahead. A membership is paid for each period and may renew by itself. One that fits covers a booking by itself: `covered_by` and `left_to_pay` in the appointment. Payments are only recorded: ask how it was paid, and never say a card was charged.

| Tool | Use it to |
| --- | --- |
| `list_plans` | See what the place sells: `kind`, `sessions`, `at_most_per_week`, `months`, `renews_by_itself`, what it covers, `price`, `on_web_page`, how many customers hold it. |
| `save_plan` | Owner. Add one, or change one with `plan_id` (only what you give changes). `PACK` needs `name`, `sessions`, `price`; `months` makes it expire. `MEMBERSHIP` needs `name` and `price`; `months` is the period (default 1), `sessions` and `at_most_per_week` limit it. Also `service_ids` (`null`: every service), `on_web_page`, `once_per_customer`, `active`. Customers who hold it keep their terms. |
| `remove_plan` | Owner. Take it off the list; customers who hold it keep it. `save_plan` with `active: false` only stops selling it. |
| `list_passes` | See who holds one and what is left. `show`: `active` (default), `requests`, `needs_attention` (requests, owed, ending within a week) or `ended`. |
| `sell_pass` | Sell a plan to a customer: `customer_id`, `plan_id`, `payment` (CASH, CARD, TRANSFER, OTHER, or LATER when it is still owed: ask, do not guess). Optional `price`, `start_date`, `sessions_used` (sold before, on paper), `cover_booked_visits` (default true), `notify`. `force` sells a once-per-customer plan again, only on the user's word. |
| `answer_pass_request` | Answer a customer who asked to buy: `accept: true` with `payment`, or `accept: false`. They are told, unless `notify` is false. |
| `take_pass_payment` | Record that what is owed was paid: one sold with LATER, or a new period. `method`, `amount` (default its price). |
| `change_pass` | Manager. `add_sessions` (negative takes away), `last_day`, `renews`, `price` (from the next period), `on_hold_from` and `on_hold_until` (`null` ends the hold). Counts the visits ahead it no longer covers: they stay booked and are paid for as usual. |
| `end_pass` | Manager. End it today; `refund` records what was given back and moves no money; its method ONLINE gives back what was paid online (`of_which_online` at most; simulated) and tells the customer. Confirm with the user first. |
| `use_pass` | Change what covers an open visit (REQUESTED or BOOKED): `pass_id`, or `null` for none. `can_use` lists the ones that would cover it. |
| `return_session` | After a covered visit was CANCELLED or NO_SHOW: `returned: true` gives the session back, `false` counts it as used. |

## Forms to sign

Health declarations and consents. A booking asks for the forms of its services by itself and sends the link. Only the customer signs. The answers are private: only for the team.

| Tool | Use it to |
| --- | --- |
| `list_forms` | See the place's forms: words, questions, which services ask for each, how long a signature counts, how many signed or wait. `ready_to_start_from` has forms to begin with: a start, not legal advice. |
| `save_form` | Owner. Add one (`starter` from `ready_to_start_from`, or `name`), or change one with `form_id`. `intro`, `questions` (the whole list: `kind` YESNO, TEXT, CHOICE, AGREE or DATE, `text`, `must_answer`, `options`, `alert_team_on_yes`), `signed_by_hand`, `counts_for_months` (0: one visit, `null`: for good, default 12), `ask_by_itself`, `service_ids` (`null`: every service), `active`. `ask_again` makes everyone sign again: only when the user asked. |
| `remove_form` | Owner. Take it off the list, with the requests nobody answered. What was signed stays. |
| `get_signed_form` | Read one customer's form by `signed_form_id` (from `forms` in `get_customer` or `get_appointment`): the words, the answers, who signed and when; for one that waits, the link to sign. |
| `send_form` | Send the link: `appointment_id` alone for everything a visit still needs (also to remind), or `customer_id` with `form_id`. `notify: false` only prepares it. |
| `remove_signed_form` | Take back a request nobody answered; or delete a signed form for good, which needs a manager and the user asking for exactly that. |

## Lists from a file

| Tool | Use it to |
| --- | --- |
| `import_customers` | Manager. Bring in customers from `csv` (the file's text) or `rows` (`name`, `phone`, optional `email`, `language`, `notes`, `address`). Known numbers are left as they are; `fill_missing` adds only what they lacked. Nobody is messaged. |
| `import_services` | Owner. The same for services: `name`, `duration_minutes`, `price`, optional `category`, `description`, `buffer_minutes`. A name the place already uses is left out. |
| `list_imports` | See what was brought in (`kind`: CUSTOMERS or SERVICES), what came of it, and whether it was taken back. |
| `undo_import` | Take one back by `import_id`: what it added goes, except what was used since. Only when the user asked. |

Run an import with `check_only: true` first and show the user the numbers: `columns_read`, how many are new or already here, and `left_out` with the reason. `columns` corrects how the columns were read. At most 2000 rows of a file, or 200 `rows`, in one call.

## Ratings and the waiting list

| Tool | Notes |
| --- | --- |
| `list_ratings` | What customers rated their visits (1 to 5 stars, maybe words), newest first, with `may_show_on_page` and `on_page`. |
| `show_rating_on_page` | Manager. Shows a rating on the public page or takes it off. Only 4 stars or more with words. |
| `list_waitlist` | Who waits for a time on a day, from today on, in the order they are offered one. `kept_for_them`: a time kept for them until the moment shown, busy for everyone else; `told_a_time_freed_up`: they were told and book by themselves. |
| `add_to_waitlist` | `customer_id`, `date`, `service_ids`, optional `staff_id`, `not_before` and `done_by` (the hours that suit), `book_at_once` (only when the customer said so: booked without asking again), `note`. A freed time that suits is kept for them and they are asked on WhatsApp, as the place's `waiting_list` rule says. At most 3 days at once. |
| `offer_time` | Offer a waiting customer a time now, whoever is before them: `waitlist_id`, optional `start_time` (left out: the first that suits). It is kept for them and they are asked on WhatsApp. |
| `remove_from_waitlist` | By `waitlist_id`. |

## Conversations

| Tool | Notes |
| --- | --- |
| `list_conversations` | The inbox, newest first. `unread: true` for those waiting for an answer; `search`. Each: last message, unread count, next visit, `free_text`. |
| `list_messages` | One conversation, oldest first (`limit`, default 50): `from` customer, place or note; `by` for the place's messages. `mark_read` clears unread. |
| `send_message` | Free text; only inside the 24-hour window. Marks the conversation as read. |
| `send_template` | `hello`, `book_again`, `reminder` or `after_visit`. Works at any time; the text is fixed and in the customer's language. |

## Numbers

| Tool | Notes |
| --- | --- |
| `get_insights` | Manager. `from` … `to` (default the last 30 days, at most 62): visits, done, still ahead, cancelled, `did_not_come` and its percent, `taken`, `expected_from_visits_ahead`, customers and new ones, `by_staff` (`filled_percent`), `top_services`, `by_weekday`. |

## Local playground only

Offered by the server only when it runs on the developer's machine. They act as the customer, through the customer's own page.

| Tool | Notes |
| --- | --- |
| `customer_first_message` | Someone new writes for the first time: `name`, `phone`, `text`. They become a customer and get the welcome. |
| `customer_send_message` | A message from the customer; opens the 24-hour window. |
| `customer_find_times` | The times the customer is offered (grid, notice and how far ahead apply). Takes `others` and `in_a_row`. |
| `customer_book` | Books as the customer; REQUESTED when the place's `auto_confirm` is off. Takes `for`, `others` and `in_a_row` (up to 6 people). |
| `customer_confirm` | Says "I am coming" to a BOOKED appointment that has not started. |
| `customer_answer_reminder` | Taps a button under the newest reminder: `coming` true confirms; false cancels nothing, the place answers with the link to move or cancel. |
| `customer_pay` | Pays online as the customer (simulated): `appointment_id` or `pass_id`; with neither it lists what can be paid. |
| `customer_wait` | Asks to wait for a time on a day: `not_before`, `done_by`, `book_at_once`. |
| `customer_answer_offer` | Answers a time kept for them: `waitlist_id`, `take_it`. |
| `customer_sign_form` | Fills in and signs a form that waits: `signed_form_id`, `answers`, `full_name`. |
| `customer_ask_for_pass` | Asks to buy a membership or pack that is on the web page; the place answers with `answer_pass_request`. |
| `customer_cancel`, `customer_reschedule` | Until `cancel_hours` before the appointment. `everyone: true` for all who were booked together; `customer_reschedule` also takes `following`. |
| `customer_rate` | Rates a DONE visit as the customer: `stars`, `words`. |

## Error codes worth knowing

| Code | Means | Do |
| --- | --- | --- |
| `place_needed` | The person works in several places | Give `place_id`; ask the user which |
| `error.outside_hours`, `error.slot_taken`, `error.staff_service` | The time does not fit | Offer times from `find_free_times`; `force` only on the user's word |
| `error.resource_taken` | A room or equipment the service needs is in use then | Another time; `force` only on the user's word |
| `error.no_class` | The service is a class and there is none at that time | `list_classes` or `find_free_times`; `add_class` puts one there |
| `error.class_full` | No place left in the class | Another class; `force` adds one over the limit, only on the user's word |
| `error.class_alone` | A class was booked together with another service | Book the other service as a visit of its own |
| `error.already_in_class` | The customer already has a place in it | Tell the user |
| `error.address_needed` | The visit is at the customer and no address is known | Ask for it and give `address` |
| `error.class_has_more` | More people are booked than the new `places` | Ask who to cancel first |
| `error.classes_ahead` | It still has classes on the calendar | `cancel_class` first, on the user's word |
| `error.lines_mismatch` | `staff_ids` does not have one entry per line | `plan_visit` shows the lines; a package counts as its parts |
| `error.invalid_processing` | A setting time that does not fit inside its service | `after_minutes` + `minutes` at most the length |
| `error.wrong_status`, `error.too_early` | The appointment is not where the tool needs it | The answer carries `appointment_now` |
| `error.pass_not_covering` | That membership or pack does not cover the visit | `can_use` from `use_pass`, or book with `pass_id: null` |
| `error.plan_once` | The customer already had this once-per-customer plan | Tell the user; `force` in `sell_pass` only on their word |
| `error.online_off` | Online payments are switched off | Record what was paid instead; an owner can switch `customers_pay_online` on |
| `error.nothing_to_pay` | Already paid, covered, cancelled, or a request without a deposit | Tell the user |
| `error.group_twice`, `error.group_size`, `error.group_class`, `error.group_series` | People booked together: one entry per person, up to 8, all in the same class or none, and no `repeat` | Fix `others` |
| `error.group_move`, `error.series_move_only` | `everyone` or `following` was given with something it cannot change | Change the rest one appointment at a time |
| `error.offer_over`, `error.no_time_fits` | The kept time is gone, or nothing suits them that day | `list_waitlist`, `find_free_times` |
| `error.window_closed` | More than 24 hours since the customer wrote | `send_template` |
| `error.phone_taken` | The customer is already on the list | `list_customers` with the phone |
| `error.not_allowed` | The person's role does not allow it | Tell the user; do not retry |
| `error.staff_has_appointments` | The staff member has history | `update_staff` with `active: false` |
| `invalid_argument` | An id is mistyped or of the wrong kind | Copy it again from the tool the hint names |
