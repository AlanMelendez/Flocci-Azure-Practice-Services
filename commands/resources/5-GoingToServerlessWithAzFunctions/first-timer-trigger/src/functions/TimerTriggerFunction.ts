import { app, InvocationContext, Timer } from "@azure/functions";

export async function TimerTriggerFunction(myTimer: Timer, context: InvocationContext): Promise<void> {
    context.log('Timer function processed request.');
}

app.timer('TimerTriggerFunction', {
    schedule: '0 */5 * * * *',
    handler: TimerTriggerFunction
});
