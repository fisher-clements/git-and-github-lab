library(shiny)

# This app uses only Shiny and browser-native CSS/JavaScript, making it
# suitable for deployment to shinyapps.io without additional packages.
sections <- data.frame(
  label = c("Ruby", "Tangerine", "Gold", "Lime", "Emerald", "Teal",
            "Sky", "Sapphire", "Violet", "Orchid", "Rose", "Coral"),
  color = c("#e63946", "#f77f00", "#fcbf49", "#a7c957", "#2a9d8f", "#00b4d8",
            "#4895ef", "#3a0ca3", "#7209b7", "#b5179e", "#ef476f", "#ff6b6b"),
  stringsAsFactors = FALSE
)

sector_size <- 360 / nrow(sections)
wheel_gradient <- paste0(
  "conic-gradient(from 0deg, ",
  paste(sprintf("%s %0.2fdeg %0.2fdeg", sections$color,
                (seq_len(nrow(sections)) - 1) * sector_size,
                seq_len(nrow(sections)) * sector_size), collapse = ", "),
  ")"
)

wheel_labels <- lapply(seq_len(nrow(sections)), function(i) {
  angle <- (i - 1) * sector_size + sector_size / 2
  tags$span(
    class = "wheel-label",
    style = sprintf(paste0("transform: translate(-50%%, -50%%) rotate(%0.2fdeg) ",
                           "translateY(calc(-1 * min(30vw, 175px))) rotate(-%0.2fdeg);"),
                    angle, angle),
    sections$label[i]
  )
})

ui <- fluidPage(
  tags$head(
    tags$title("Roulette Wheel"),
    tags$style(HTML("\
      body { background: #f5f7fb; color: #172033; font-family: system-ui, sans-serif; }
      .roulette-card { max-width: 660px; margin: 28px auto; padding: 28px 22px 34px;
        text-align: center; background: white; border-radius: 22px;
        box-shadow: 0 12px 32px rgba(28, 46, 79, .12); }
      .wheel-stage { position: relative; width: min(80vw, 470px); aspect-ratio: 1;
        margin: 28px auto 24px; }
      .wheel { position: absolute; inset: 0; border-radius: 50%;
        border: 9px solid #172033; background: var(--wheel-gradient);
        box-shadow: 0 7px 0 #172033, 0 14px 22px rgba(23, 32, 51, .25);
        overflow: hidden; will-change: transform; }
      .wheel::after { content: ''; position: absolute; inset: 0; border-radius: 50%;
        background: repeating-conic-gradient(from 0deg, transparent 0deg 29.3deg,
        rgba(255,255,255,.65) 29.3deg 30deg); pointer-events: none; }
      .wheel-label { position: absolute; left: 50%; top: 50%; transform-origin: center;
        color: #fff; font-size: clamp(10px, 2.6vw, 15px); font-weight: 800;
        text-shadow: 0 1px 2px rgba(0,0,0,.55); white-space: nowrap; z-index: 1; }
      .hub { position: absolute; width: 74px; height: 74px; left: 50%; top: 50%;
        transform: translate(-50%, -50%); border-radius: 50%; background: #fff;
        border: 8px solid #172033; box-shadow: 0 2px 5px rgba(0,0,0,.25); z-index: 2; }
      .pointer { position: absolute; left: 50%; top: -17px; transform: translateX(-50%);
        width: 0; height: 0; border-left: 24px solid transparent; border-right: 24px solid transparent;
        border-top: 0; border-bottom: 50px solid #172033; z-index: 4; filter: drop-shadow(0 2px 1px rgba(0,0,0,.2)); }
      #spinButton { border: 0; border-radius: 999px; padding: 13px 32px; font-size: 17px;
        font-weight: 750; background: #3a0ca3; color: #fff; box-shadow: 0 4px 0 #250763; }
      #spinButton:hover { background: #4b13bd; } #spinButton:disabled { opacity: .55; cursor: wait; }
      .status { min-height: 28px; margin: 18px 0 4px; color: #526078; font-size: 17px; }
      .result { min-height: 42px; color: #172033; font-size: 26px; font-weight: 800; }
      .analysis-panel { margin: 34px auto 0; max-width: 580px; text-align: left;
        padding: 24px; border-radius: 16px; background: #f3f0ff; }
      .analysis-panel h2 { margin-top: 0; color: #3a0ca3; text-align: center; }
      .analysis-panel .form-group { margin-bottom: 14px; }
      .metrics { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin: 18px 0; }
      .metric { padding: 13px 8px; border-radius: 11px; background: #fff; text-align: center; }
      .metric-label { display: block; color: #526078; font-size: 12px; font-weight: 700; text-transform: uppercase; }
      .metric-value { display: block; margin-top: 5px; color: #172033; font-size: 19px; font-weight: 800; }
      #simulateButton { display: block; width: 100%; border: 0; border-radius: 9px; padding: 11px;
        font-size: 16px; font-weight: 750; background: #3a0ca3; color: #fff; }
      .simulation-result { margin: 15px 0 0; min-height: 26px; text-align: center; font-size: 16px; font-weight: 650; }
      .method-note { margin: 16px 0 0; color: #526078; font-size: 13px; line-height: 1.45; }
      @media (max-width: 420px) { .metrics { grid-template-columns: 1fr; } }
    ")),
    tags$script(HTML("\
      (function() {
        var currentRotation = 0;
        Shiny.addCustomMessageHandler('spinWheel', function(message) {
          var wheel = document.getElementById('roulette-wheel');
          if (!wheel) return;
          var sector = 360 / message.total;
          var targetMod = (360 - (message.index * sector + sector / 2)) % 360;
          var currentMod = ((currentRotation % 360) + 360) % 360;
          var adjustment = (targetMod - currentMod + 360) % 360;
          currentRotation += 5 * 360 + adjustment;
          wheel.style.transition = 'transform 5.2s cubic-bezier(.12,.7,.12,1)';
          wheel.style.transform = 'rotate(' + currentRotation + 'deg)';
          window.setTimeout(function() {
            Shiny.setInputValue('spin_finished', Date.now(), {priority: 'event'});
          }, 5250);
        });
      })();
    "))
  ),
  div(class = "roulette-card",
      h1("Roulette Wheel"),
      p("Every section has the same chance of being selected."),
      div(class = "wheel-stage",
          div(class = "pointer"),
          div(id = "roulette-wheel", class = "wheel", style = paste0("--wheel-gradient: ", wheel_gradient, ";"),
              wheel_labels,
              div(class = "hub"))),
      uiOutput("spin_control"),
      div(class = "status", textOutput("status")),
      div(class = "result", textOutput("result")),
      div(class = "analysis-panel",
          h2("12-Section Wheel Betting Lab"),
          p("The calculations below use the same 12 equal-probability sections shown in the wheel above."),
          selectInput("bet_type", "Bet type", choices = c(
            "Exact section (10:1 payout)" = "exact",
            "Three adjacent sections (2.75:1 payout)" = "trio",
            "Half of the wheel (0.9:1 payout)" = "half"
          )),
          conditionalPanel("input.bet_type == 'exact'",
            selectInput("exact_section", "Section to cover", choices = sections$label)),
          conditionalPanel("input.bet_type == 'trio'",
            selectInput("trio_group", "Three-section group", choices = c(
              "Ruby, Tangerine, Gold" = "1", "Lime, Emerald, Teal" = "4",
              "Sky, Sapphire, Violet" = "7", "Orchid, Rose, Coral" = "10"))),
          conditionalPanel("input.bet_type == 'half'",
            selectInput("half_group", "Half of the wheel", choices = c(
              "Ruby through Teal (sections 1–6)" = "1", "Sky through Coral (sections 7–12)" = "7"))),
          numericInput("stake", "Stake per spin ($)", value = 5, min = 0.01, step = 0.50),
          div(class = "metrics", uiOutput("bet_metrics")),
          numericInput("rounds", "Number of simulated spins", value = 100, min = 1, max = 100000, step = 1),
          actionButton("simulateButton", "Simulate repeated bets"),
          div(class = "simulation-result", textOutput("simulation_result")),
          p(class = "method-note", "This is a simplified 12-section roulette model. Each section has a 1-in-12 chance. The listed payouts are slightly below fair odds, creating a house edge; the simulation uses these exact same probabilities and payouts.")
      )
  )
)

server <- function(input, output, session) {
  spinning <- reactiveVal(FALSE)
  chosen <- reactiveVal(NULL)
  last_spin <- reactiveVal(NULL)

  output$spin_control <- renderUI({
    button <- actionButton("spinButton", if (spinning()) "Spinning..." else "Spin the wheel")
    if (spinning()) button$attribs$disabled <- "disabled"
    button
  })

  output$status <- renderText({
    if (spinning()) "The wheel is spinning..."
    else if (is.null(chosen())) "Press the button to play."
    else "The wheel has stopped."
  })

  output$result <- renderText({
    if (is.null(chosen()) || spinning()) return("")
    spin <- last_spin()
    outcome <- if (spin$won) "Your selected bet wins!" else "Your selected bet loses."
    paste("Selected:", chosen()$label, "—", outcome)
  })

  observeEvent(input$spinButton, {
    req(!spinning())
    # sample.int makes each of the twelve outcomes equally likely.
    selection <- sample.int(nrow(sections), size = 1)
    bet <- bet_details()
    chosen(sections[selection, , drop = FALSE])
    last_spin(list(won = selection %in% bet$indices, bet = bet$name))
    spinning(TRUE)
    session$sendCustomMessage("spinWheel", list(index = selection - 1, total = nrow(sections)))
  })

  observeEvent(input$spin_finished, {
    spinning(FALSE)
  }, ignoreInit = TRUE)

  bet_details <- reactive({
    switch(input$bet_type %||% "exact",
      exact = {
        selected <- match(input$exact_section %||% sections$label[1], sections$label)
        list(name = "exact-section", indices = selected, probability = 1 / 12, payout = 10)
      },
      trio = {
        first <- as.integer(input$trio_group %||% "1")
        list(name = "three-section", indices = first:(first + 2), probability = 3 / 12, payout = 2.75)
      },
      half = {
        first <- as.integer(input$half_group %||% "1")
        list(name = "half-wheel", indices = first:(first + 5), probability = 6 / 12, payout = 0.9)
      }
    )
  })

  output$bet_metrics <- renderUI({
    bet <- bet_details()
    stake <- input$stake %||% 5
    expected_per_dollar <- bet$probability * bet$payout - (1 - bet$probability)
    tagList(
      div(class = "metric", span(class = "metric-label", "Win probability"),
          span(class = "metric-value", sprintf("%.2f%%", 100 * bet$probability))),
      div(class = "metric", span(class = "metric-label", "House edge"),
          span(class = "metric-value", sprintf("%.2f%%", -100 * expected_per_dollar))),
      div(class = "metric", span(class = "metric-label", "Expected loss / spin"),
          span(class = "metric-value", sprintf("$%.2f", abs(expected_per_dollar * stake))))
    )
  })

  simulation <- eventReactive(input$simulateButton, {
    bet <- bet_details()
    stake <- input$stake %||% 5
    rounds <- as.integer(input$rounds %||% 100)
    wins <- rbinom(1, size = rounds, prob = bet$probability)
    net <- wins * bet$payout * stake - (rounds - wins) * stake
    list(wins = wins, rounds = rounds, net = net, expected = rounds * stake *
           (bet$probability * bet$payout - (1 - bet$probability)))
  })

  output$simulation_result <- renderText({
    sim <- simulation()
    req(sim)
    paste0("Simulation: ", sim$wins, " wins in ", sim$rounds, " spins | Net: ",
           sprintf("$%+.2f", sim$net), " | Long-run expected loss: ",
           sprintf("$%.2f", abs(sim$expected)))
  })
}

shinyApp(ui, server)
