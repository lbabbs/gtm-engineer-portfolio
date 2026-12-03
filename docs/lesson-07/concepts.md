# Lesson 7: Concepts (in my own words)

## 1. Why is blindly retrying a create dangerous?
Since n8n gave up after 150 milliseconds, it gave up before it received a response from HubSpot about whether the task was saved or not. So it does not know whether there's a task or not. There are two possible states: the request never landed and there is no task, or HubSpot saved the task and the reply came back too late. If a task was created and we retried, n8n would send the same thing again and create a duplicate task. That's why Create Task never retries, and a human checks HubSpot before replaying.

My timeout test (l07-timeout-001) landed in the first state: 0 tasks, so the replay was safe.

## 2. Why is retrying a 401 pointless?
A 401 means we do not have the proper authentication token to access the HubSpot CRM through the HTTP API call. Nothing will change until we get the correct token, so there's no reason to try again. Retries also cost something: each event waited about 4 seconds longer (1.6 s normal vs 6.2 to 6.4 s with retries), and the wasted calls count toward HubSpot's rate limit.

## 3. What's the difference between the review queue and the error log?
The error log tells us that something went wrong. The review queue shows us what went wrong and gives us a chance to go back, fix it, and record what was changed or resolved. Only the queue can be used to recover, because it holds the original event (input_json). The error log doesn't have the event, so you can't replay from it.

## 4. Why do we need Stop and Error?
n8n sends a failed HubSpot call down the error output to the review queue, and because everything worked the way we set it up, it marks the execution as successful. But it is technically an error, so we use Stop and Error to mark it as failed. That is what triggers the error handler workflow we built.

## 5. Why did malformed JSON leave no trace in L05, and why is the text/plain version visible now?
In L05 the malformed JSON was rejected at the front door. n8n's web server tries to parse anything labeled application/json and returned a 422 before any node ran, even the Webhook node. So there was never an execution and nothing was logged.

Now the webhook takes the raw body and a Parse JSON node tries to parse it inside the workflow. It doesn't fix the JSON. If parsing fails, the error output sends the event to the review queue and the caller gets a 400. This only works when the sender labels the body as text. Broken JSON labeled as application/json is still rejected at the door today.

## 6. Why did the contact survive the race but the task didn't?
Because of the upsert, HubSpot looked for the external ID, saw the contact already existed, and simply updated it. HubSpot itself enforces that only one contact can have that external ID.

For the task, both copies were sent at the same time, and there's a delay between the search and the create. Both searches ran before either task showed up in HubSpot's search (the search index lags a few seconds behind writes), so both found nothing and both created a task. Our workflow was the one enforcing "only one," using a search that can be out of date. The fix (L08) is a check the database enforces: a processed-events table with a unique event_id, written before Create Task.
