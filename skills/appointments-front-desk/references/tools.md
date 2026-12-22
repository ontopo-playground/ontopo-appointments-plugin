# Spots Appointments tools

Tools that work in a place take `place_id` only when the person works in more than one. Tools that take an `appointment_id` or a `customer_id` know the place from it. Reading tools take `language` (`he` or `en`).

## The place and its setup

| Tool | Use it to |
| --- | --- |
| `list_places` | See where you can work: accounts, your role in each, and places with their ids, requests waiting and unread conversations. `search` finds one by name. |
| `get_setup` | Read one place: details, `today` and `time_now`, `opening_hours` (by day: `sun` … `sat`, each a list of `"HH:mm-HH:mm"`), `booking_rules` (with `deposit`), `automatic_messages`, `professions` (the fields of work: id, name), `services` (id, length, `profession`, `setting_time`, `package_of`, pause after, price, active), `staff` (id, the `services` and `professions` they do, their hours, `customers_can_pick`, `is_you`) and `web_page`. |
| `update_place` | Owner. Change `opening_hours` (days left out stay), `kind`, `address`, `phone`, and the booking rules: `slot_minutes`, `min_notice_minutes`, `max_days_ahead`, `cancel_hours`, `auto_confirm`, `reminder_hours`, `deposit` (`{amount, from_customers_who_did_not_come_before, for_visits_of_minutes_or_longer?}` or `null`), and the messages the place sends by itself: `welcome_new_customer`, `reply_when_closed`, `invite_back_when_due`, `thanks_after_visit`. |
| `set_professions` | Owner. The whole list of the place's fields of work: `professions: [{id, name: {en, he}}]`. One left out is taken off its services and staff. `[]` for none. |
| `add_service` | Owner. `name` (`{en, he}`), `duration_minutes`, `price`; optional `group`, `description`, `pause_after_minutes`, `active`, `profession_id`, `setting_time` (`{after_minutes, minutes}`: the customer waits and the staff member is free), `includes` (service ids: makes it a package, with its own price and the length of its parts). |
| `update_service` | Owner. Only what you give changes. `active: false` stops offering it. `profession_id: null` and `setting_time: null` clear; `includes: []` makes a package a plain service again. |
| `remove_service` | Owner. For good; booked appointments keep it. |
| `add_staff` | Owner. `name`; optional `title`, `service_ids`, `profession_ids` (they do every service of these fields of work) or `does_all_services`, `customers_can_pick`, `color`. Starts on the opening hours. |
| `update_staff` | Owner. Only what you give changes. `active: false` for someone who left. |
| `remove_staff` | Owner. Only someone who was never booked. |
| `update_web_page` | Owner. The public page's words: `tagline`, `about`, `highlights` (whole list, at most 8), `instagram`, `website`, `show_prices`. |
| `add_photo`, `remove_photo` | Owner. A photo by https link: `where` is the place's gallery (`cover: true` puts it first), a staff member's work or own picture, or a service's picture. Files are uploaded in the app only. |

## The day

| Tool | Use it to |
| --- | --- |
| `get_today` | Start the day. `board`: each staff member's `state`, `now_with`, `next`, `free_from`, `visits`, `left`. `visits_today` in order, each with a `state`: `upcoming`, `late`, `arrived`, `in_progress`, `to_close`, `done`, `did_not_come`. Also `requests_to_answer`, `visits_to_close_from_earlier_days`, `customers_who_wrote`, `follow_ups`, `free_time_left`, `waiting_for_a_time_today`, `due_for_a_visit` and `numbers`. |
| `mark_arrived` | The customer walked in (a BOOKED appointment of today). `arrived: false` takes it back. Changes nothing else. |
| `find_customer_visits` | `search` a name or a phone number: the matching customers with their visits ahead and their last one. The answer to "when is … coming?". |

## The calendar

| Tool | Use it to |
| --- | --- |
| `get_calendar` | See days `from` … `to` (default today, at most 31): for each staff member `works` (the hours that day, after time off and extra hours), `time_off` and `extra_hours` with ids, and `appointments` in order (a visit that passes between people is under each of them, with its `lines`). `staff_id` narrows; `include_cancelled` adds cancelled ones. Also `waiting_for_the_place`. |
| `find_free_times` | Start times at which the whole visit of `service_ids` fits, for `staff_id` (on every line they do), `staff_ids` (who each line is with) or anyone who does them; `visit.lines` shows the lines and each day's `staff` is who the visit starts with; `from` a day for `days` (default 3, at most 14). `free` is a list of ranges on the grid: `"09:00-11:30"` is every `every_minutes` step in it, `"13:15"` one time. `appointment_id` when moving one. |
| `set_working_hours` | Manager. A staff member's usual week: `follows_opening_hours: true`, or `hours` by day (days left out stay). |
| `add_time_off` | Close a `date` (or `date` … `to_date`) for `staff_id`, or for the whole place when left out. Whole day, or `start_time` + `end_time`. Returns `change_ids` and `still_booked`: appointments inside it, which stay booked. |
| `add_extra_hours` | Open `start_time` … `end_time` on a date outside the usual week. |
| `remove_schedule_change` | Undo one time off or extra hours entry by `change_id`. |

## Appointments

| Tool | Notes |
| --- | --- |
| `list_appointments` | A page at a time, by `from`, `to`, `staff_id`, `customer_id`, `status`. `waiting: true` returns `requests_to_answer` and `visits_to_close` instead. Pass `next_cursor` back as `cursor`. |
| `plan_visit` | How a visit would be placed at one `date` and `start_time`, without booking: `lines` (service, staff, from–to, `setting_minutes`), `staff_ids` to pass on, `fits`, and the `rule` in the way when it does not. `customer_id` tries their usual person first; `appointment_id` when moving one. |
| `get_appointment` | One appointment in full, its `lines` (service, staff, `start_time`, `end_time`, `setting_time`), `arrived_at`, its customer (with `free_text`) and whether the customer can still change it alone. |
| `book_appointment` | `customer_id` or `customer` `{name, phone, language?}`; `service_ids`, `date`, `start_time`. Optional `staff_id` (the person asked for: every line they do; left out, whoever is free), `staff_ids` (one per line, `null` for whoever is free), `duration_minutes`, `price`, `note`, `notify` (default true), `force`. Returns the appointment, `customer_told` and `warnings` when forced. |
| `reschedule_appointment` | Any of `date`, `start_time`, `staff_id`, `staff_ids`, `service_ids`, `duration_minutes`, `price`; `force`, `notify`. REQUESTED or BOOKED only. |
| `cancel_appointment` | `reason` (internal), `notify`. REQUESTED or BOOKED only. |
| `confirm_request` | REQUESTED → BOOKED; the customer gets the confirmation. |
| `decline_request` | REQUESTED → CANCELLED; the customer is offered another time. |
| `take_deposit` | Records that the customer paid the deposit their own booking needed (`method`). The request is then confirmed with `confirm_request`. |
| `complete_appointment` | BOOKED → DONE, on its day or later. `amount` (default the price; 0 for nothing taken), `method` CASH, CARD, TRANSFER or OTHER. |
| `mark_no_show` | BOOKED → NO_SHOW, once the start time has passed. |
| `reopen_appointment` | DONE, NO_SHOW or CANCELLED → BOOKED; a recorded payment is removed. `force` when the time no longer fits. |
| `set_appointment_note` | The team's note; empty removes it. |

## Customers

| Tool | Notes |
| --- | --- |
| `list_customers` | A page at a time. `search` by name, phone (any form) or email; `upcoming: true` for those with a visit ahead; `due: true` for those whose usual gap between visits has passed with nothing booked. Each: next and last visit, visits, `did_not_come`, `spent`, unread messages. |
| `get_customer` | Details, `notes`, `usual_staff`, `their_people` (every staff member they came to: visits, last visit, what for), `usual_staff_id`, `usual_services`, `book_again` (the last visit's `service_ids` and `staff_ids`, ready for `book_appointment`), numbers, flags and follow-up, `team_comments`, `photos`, `free_text`, `their_page_path` and their appointments, newest first. |
| `create_customer` | `name`, `phone`; optional `email`, `language`, `notes`. One per phone number. |
| `update_customer` | Any of the same, and `usual_staff_id` (`null` clears), `flags` (`vip`, `late`, `sensitive`; the whole set), `follow_up` (`{by_date, what}`, shows in `get_today`; `null` when done). `notes` replaces the whole note. |
| `add_customer_comment`, `remove_customer_comment` | A comment on the customer's card, for the team only. |
| `add_customer_photo`, `remove_customer_photo` | A photo on the card by https link (before and after, a colour). Team only. |

## Ratings and the waiting list

| Tool | Notes |
| --- | --- |
| `list_ratings` | What customers rated their visits (1 to 5 stars, maybe words), newest first, with `may_show_on_page` and `on_page`. |
| `show_rating_on_page` | Manager. Shows a rating on the public page or takes it off. Only 4 stars or more with words. |
| `list_waitlist` | Who waits for a time on a day, from today on, and whether they were told a time freed up. |
| `add_to_waitlist` | `customer_id`, `date`, `service_ids`, optional `staff_id`, `note`. They are told on WhatsApp when a time frees up. At most 3 days at once. |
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
| `customer_send_message` | A message from the customer; opens the 24-hour window. |
| `customer_find_times` | The times the customer is offered (grid, notice and how far ahead apply). |
| `customer_book` | Books as the customer; REQUESTED when the place's `auto_confirm` is off. |
| `customer_cancel`, `customer_reschedule` | Until `cancel_hours` before the appointment. |
| `customer_rate` | Rates a DONE visit as the customer: `stars`, `words`. |

## Error codes worth knowing

| Code | Means | Do |
| --- | --- | --- |
| `place_needed` | The person works in several places | Give `place_id`; ask the user which |
| `error.outside_hours`, `error.slot_taken`, `error.staff_service` | The time does not fit | Offer times from `find_free_times`; `force` only on the user's word |
| `error.lines_mismatch` | `staff_ids` does not have one entry per line | `plan_visit` shows the lines; a package counts as its parts |
| `error.invalid_processing` | A setting time that does not fit inside its service | `after_minutes` + `minutes` at most the length |
| `error.wrong_status`, `error.too_early` | The appointment is not where the tool needs it | The answer carries `appointment_now` |
| `error.window_closed` | More than 24 hours since the customer wrote | `send_template` |
| `error.phone_taken` | The customer is already on the list | `list_customers` with the phone |
| `error.not_allowed` | The person's role does not allow it | Tell the user; do not retry |
| `error.staff_has_appointments` | The staff member has history | `update_staff` with `active: false` |
| `invalid_argument` | An id is mistyped or of the wrong kind | Copy it again from the tool the hint names |
