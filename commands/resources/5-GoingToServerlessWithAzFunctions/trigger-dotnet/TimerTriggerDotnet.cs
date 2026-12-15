using System;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace trigger_dotnet;

public class TimerTriggerDotnet
{
    private readonly ILogger _logger;

    // Import the local.settings.json file to get the logger factory and create a logger instance for this class.
    private readonly IConfiguration _configuration;

    public TimerTriggerDotnet(ILoggerFactory loggerFactory, IConfiguration configuration)
    {
        _logger = loggerFactory.CreateLogger<TimerTriggerDotnet>();
        _configuration = configuration;
    }

    [Function("TimerTriggerDotnet")]
    //public void Run([TimerTrigger("*/5 * * * * *")] TimerInfo myTimer)
        public void Run([TimerTrigger("%FUNCTIONS_TIMER_TRIGGER%")] TimerInfo myTimer)

    {
        _logger.LogInformation("C# Timer trigger function executed at: {executionTime}", DateTime.Now);
        
        if (myTimer.ScheduleStatus is not null)
        {
            _logger.LogInformation("Next timer schedule at: {nextSchedule}", myTimer.ScheduleStatus.Next);
        }
    }
}