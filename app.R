#
# This is a Shiny web application. You can run the application by clicking
# the 'Run App' button above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#

library(shiny)
library(rpart)
library(rpart.plot)

# Define UI for application ----------------------
ui <- fluidPage(

    # Application title------------------------------------------
    titlePanel("Predicting Legendary Pokémon with Decision Trees"),

    # Sidebar with a slider input for number of bins will be created for the model tab-----------
    sidebarLayout(
      sidebarPanel(
        
        h4("Decision Tree Parameters"),
        
        sliderInput(
          inputId = "train_percent",
          label="Training Data %",
          min=50,
          max=90,
          value=70,
          step=5
        ),
        
        sliderInput(
          inputId = "tree_depth",
          label="Maximum Tree Depth",
          min=1,
          max=10,
          value=5,
          step=1
        ),
        
        sliderInput(
          inputId = "minisplit",
          label="Minimum Observations for a Split",
          min=2,
          max=50,
          value=25,
          step=1
      ),
      
      h4("Predictor Variables"),
      
      checkboxGroupInput(
        inputId = "predictors",
        label = "Select Variables:",
        choices = c(
          "HP"="HP",
          "Attack"="Attack",
          "Defense"= "Defense", 
          "Special Attack"="SpAtk",
          "Special Defense"="SpDef",
          "Speed"="Speed",
          "Generation"="Generation"),
        selected = c(
          "HP",
          "Attack",
          "Defense", 
          "SpAtk",
          "SpDef",
          "Speed",
          "Generation"),
        ),
      actionButton(
        inputId = "run_model",
        label="Run Decision Tree",
        class="btn-primary"
      ),
          
      br(),
      br(),
      p("Change the parameters above and click", 
        "Run Decision Tree to update model.")
        ),
      
        # Show a plot of the generated distribution
        mainPanel(
          tabsetPanel(
          #About Tab---------------------------
           tabPanel("About",
                      
           h3("Overview"),
           
           p("This app uses a Pokémon dataset to determine whether",
             "a Pokémon's attributes can predict whether",
             "it is classified as Legendary."),
           
           h3("Motivation"),
           
           p(" Pokémon is one of the most popular brands in the world.",
             "For me, it was a major pillar of my childhood. In",
             "the world of Pokémon, Legendary Pokémon are considered to be",
             "rare and extremely powerful. Therefore, I thought it would be",
             "interesting to use the skills I've learned from data science",
             "to distinguish whether a Pokémon was Legendary or Non-Legendary ",
             "based on its measurable attributes (Hp, Attack, Defense, etc.)."),
           
           h3("The Dataset"),
           
           p("The dataset was gathered from Kaggle.com, it contains 800",
             "unique Pokémon. The information included with each Pokémon is",
             "its battle statistics, type, generation, and Legendary status."),
           
           h3("Machine Learning Problem"),
           
           p("This is a simple binary classification problem, as the resulting",
             "variable has two possible outcomes: Legendary or Non-Legendary."),
           
           h3("The Algorithm"),
           
           p("A Decision Tree Classification model is used to predict",
             "if a Pokémon is Legendary or Non-Legendary."),
           
           h4("Why Decision Tree?"),
           
           p(" The Decision Tree is a supervised machine learning algorithm that",
             "classifies observations by repeatedly dividing the data into",
             "smaller groups based on predictor attributes. At each step,",
             "the algorithm selects an attribute and a threshold that best",
             "separates the observations into target classes. This continues",
             "until the resulting groups are sufficiently separated or the ",
             "chosen tree parameters prevent further splitting. Each final",
             "group, aka leaf, is assigned a predicted class based on the",
             "observations within that group."),
           
           p(" A decision tree is suitable here as the goal is to predict",
             "the outcome of a binary option of Legendary and Non-Legendary.",
             "The provided dataset contains several attributes such as HP,",
             "Attack, and Defense that are useful to differentiate between",
             "the two classes. A decision tree can also identify combinations",
             "and threshold values of these attributes that distinguish",
             "Legendary Pokémon from Non-Legendary without requiring a linear",
             "relationship between the predictors and outcome."),
           
           p(" Another reason to use this model is that it's easy to comprehend",
             "the outcome. Each Branch of the tree is a decision based on a",
             "Pokémon's attributes; the branches lead to a predicted classification.",
             "Users can see which attributes and decision rules are used to",
             "classify. The interactive nature of the app allows users to change",
             "parameters and predictor attributes, so they can observe how these",
             "choices affect the resulting tree and its classification performance."),
           
           h4("The Math Behind It"),
           
           p(" The Decision Tree here is built using the rpart package with",
             "methods = class for classification. The model repeatedly splits the",
             "training data into smaller groups based on the predictor attributes.",
             "For classification, rpart uses Gini impurity by default to determine",
             "how well a split separates Legendary and Non-Legendary Pokémon. Gini",
             "impurity measures how mixed the classes are within a node:"),
           withMathJax(HTML("$$G=1-\\sum_{k=1}^{2} p_k^2$$")),
           
           p(" where p_k is the proportion of observations belonging to class k.",
             "A node is purer when most observations belong to the same class.",
             "At each node, the algorithm considers possible splits and selects the",
             "one that produces the largest decrease in weighted impurity. If a previous",
             "node contains n observations and a split produces groups n_L and",
             "n_R observations, the weighted impurity after the split is:"),
           withMathJax(HTML("$$I_{split} = \\frac{n_L}{n}I(t_L)+\\frac{n_R}{n}I(t_R)$$
                            $$\\Delta I = I(t)-I_{split}$$")),
           
           p(" The tree will keep splitting based on its stopping and complexity",
             "controls. In this application, the maximum tree depth slider controls",
             "the number of levels the tree will have, while minimum observations for",
             "a split determine the minimum number of observations needed before the",
             "next split can occur. The rpart complexity parameter (cp) controls tree",
             "complexity and pruning through the removal of splits that provide",
             "insufficient importance. After the tree is created, each terminal node,",
             "or leaf, predicts the majority class of the observations within it, leading",
             "to either a Legendary or a Non-Legendary result"),
           
           h4("Model Evaluation"),
           
           p("The model is evaluated using predictions on the test data. The confusion",
             "matrix summarizes the correct and incorrect classifications, while accuracy",
             "measures correctness, sensitivity measures how well the model identifies",
             "Legendary Pokémon, and specificity measures how well it identifies Non-Legendary",
             "Pokémon:"),
           
           withMathJax(HTML("$$\\text{Accuracy}=\\frac{TP+TN}{TP+TN+FP}$$
                            $$\\text{Sensitivity}=\\frac{TP}{TP+FN}$$
                            $$\\text{Specificity}=\\frac{TN}{TN+FP}$$")),
           
           
           h3("Attributes"),
          
          p(" The attributes used for the model were:"),
          tags$ul(tags$li("HP"),tags$li("Attack"),tags$li("Defense"),tags$li("Special Attack"),tags$li("Special Defense"), tags$li("Speed"),tags$li("Generation"),),
          p("As these attributes are numerical characteristics of each Pokémon",
            "which aids in determining if one is Legendary or Non-Legendary.",
            "The battle statistics show the strength of the Pokémon in different ways,",
            "while Generation allows us to know when it was introduced."),
          
          p("Name and Pokédex number were not used in the model as they simply",
            "identify an individual Pokémon and speak nothing to the prediction.",
            "Types were also not used to keep this model to just numerical attributes."),
          
          h3("References"),
          
          p(" AI Usage Disclosure: I used ChatGPT to clarify concepts and Grammarly",
            "for grammar correction. No content was copied directly. Final submission",
            " reflects my original thinking."),
          
          p(" Azure.(n.d.). DecisionTreeExplorer: Simple Shiny app for visualizing",
            "simplicity/performance tradeoffs in decision tree [Computer Software]",
            " GitHub. https://github.com/Azure/DecisionTreeExplorer"),
          
          p(" Date Professor.(2020, January 16.). Web App in R: Building your first",
            "web application in R| Shiny tutorial Ep 1[Video]. Youtube.",
            " https://www.youtube.com/watch?v=tfN10IUX9Lo"),
          
          p(" StatQuest with Josh Starmer.(2021, April 25.). Decision and",
            "classification trees, clearly explained!!![Video]. Youtube.",
            " https://www.youtube.com/watch?v=_L39rN6gz7Y"),
          
           ),
          
          
          #Dataset Tab---------------------------
          
          tabPanel("Dataset",
                    
                   h2("Pokémon Dataset"),
                   
                   fluidRow(
                     column(4,h4("Total Pokémon"),textOutput("n_Pokémon")),
                     
                     column(4,h4("Legendary Pokémon"),textOutput("n_legendary")),
                     
                     column(4,h4("Non-Legendary Pokémon"),textOutput("n_nonlegendary"))),
                   
                   br(),
                  
                    h3("Summary Statistics"),
                   
                   tableOutput("data_summary"),
                   
                   br(),
                  
                    h3("Dataset Preview"),
                   
                   tableOutput("data_table")),
          
          #Explore Data Tab---------------------------
          
          tabPanel("Explore Data",
                   
                   h2("Explore Pokémon Attributes"),
                   
                   fluidRow(
                     column(6,selectInput(inputId="x_variable",label="X-axis",choices=c("HP"="HP","Attack"="Attack","Defense"="Defense","Special Attack"="SpAtk","Special Defense"="SpDef","Speed"="Speed"),
                                          selected= "Attack")),
                     
                     column(6,selectInput(inputId="y_variable",label="Y-axis",choices=c("HP"="HP","Attack"="Attack","Defense"="Defense","Special Attack"="SpAtk","Special Defense"="SpDef","Speed"="Speed"),
                                          selected= "Speed"))),
                   
                   plotOutput("scatter_plot",height="550px")),
          
          
          #Decision Tree Tab---------------------------
          
          tabPanel("Decision Tree",
                   h2("Interactive Decision Tree"),
          
          p("Use the controls on the left to change the training",
            "data percentage, max tree depth, min observations",
            "required for a split, and predictor variables"),
          
          p("After changing the parameters, click",
            "Run Decision Tree to rebuild the model"),
          
          br(),
          
          h3("Decision Tree"),
          
          plotOutput("decision_tree", height="700px"),
          
          h3("Model Summary"),
          
          verbatimTextOutput("tree_summary")
          ),
          
          #Model Performance-------------
          tabPanel("Model Performance",
                   h2("Decision Tree Performance"),
                   fluidRow(column(4,h4("Accuracy"),textOutput("accuracy")),
                            column(4,h4("Sensitivity"),textOutput("sensitivity")),
                            column(4,h4("Specificity"),textOutput("specificity"))),
                   
                   br(),
                   
                   h3("Confusion Matrix"),
                   
                   tableOutput("confusion_matrix"),
                   
                   br(),
                   
                   h3("Performance Interpretation"),
                   
                   textOutput("performance_text"))
          )
        )
      )
    )


# Define server logic ------------------
library(shiny)
library(rpart)
library(rpart.plot)

#Load The Data-----------
Pokémon<-read.csv("pokemon dataset.csv")

#Create Target Variable------------
Pokémon$Legendary<-factor(Pokémon$Legendary,levels=c(FALSE,TRUE),labels=c("Non-Legendary","Legendary"))

#server-----------------
server <- function(input, output, session) {
  
  #Dataset Info-------------------
  
  output$n_Pokémon<-renderText({nrow(Pokémon)})
  
  output$n_legendary<-renderText({sum(Pokémon$Legendary=="Legendary")})
  
  output$n_nonlegendary<-renderText({sum(Pokémon$Legendary=="Non-Legendary")})
  
  
#Summary Statistics--------------------
  
  output$data_summary<-renderTable({data.frame(
                                    Variable =c("HP","Attack","Defense", "Special Attack", "Special Defense", "Speed"),
                                    Mean= c(mean(Pokémon$HP),mean(Pokémon$Attack),mean(Pokémon$Defense),mean(Pokémon$SpAtk),mean(Pokémon$SpDef),mean(Pokémon$Speed)),
                                    Median= c(median(Pokémon$HP),median(Pokémon$Attack),median(Pokémon$Defense),median(Pokémon$SpAtk),median(Pokémon$SpDef),median(Pokémon$Speed)),
                                    Minimum= c(min(Pokémon$HP),min(Pokémon$Attack),min(Pokémon$Defense),min(Pokémon$SpAtk),min(Pokémon$SpDef),min(Pokémon$Speed)),
                                    Max= c(max(Pokémon$HP),max(Pokémon$Attack),max(Pokémon$Defense),max(Pokémon$SpAtk),max(Pokémon$SpDef),max(Pokémon$Speed))
                                    
  )})
  
#Statistical Preview------------
  output$data_table<-renderTable({head(Pokémon,10)})
  
#Exploring the Data Plot----------
output$scatter_plot<-renderPlot({
  x<-Pokémon[[input$x_variable]] 
  y<-Pokémon[[input$y_variable]]
  plot(x,y,
       col=ifelse(Pokémon$Legendary =="Legendary","red","blue"),
       pch=19,
       xlab= input$x_variable,
       ylab= input$y_variable,
      main=paste(input$x_variable, "vs.", input$y_variable))
      legend("topleft",legend=c("Non-Legendary","Legendary"), 
             col=c("blue","red"), pch=19)})

  #Build Decision Tree-------------
  model<-eventReactive(
    input$run_model,
    {#Set at least 1 predictor to be selected
      req(length(input$predictors)>=1)
      #reproducibility
      set.seed(123)
      
      #test split-------
      train_index<-sample(1:nrow(Pokémon), size = floor(nrow(Pokémon)*input$train_percent/100))
      
      train_data<-Pokémon[train_index,]
      
      test_data<-Pokémon[-train_index,]
      
      #Create Formula-------
      
      model_formula<-as.formula(paste("Legendary~",paste(input$predictors,collapse="+")))
      
      #Decision Tree--------
      
      tree_model<-rpart(formula=model_formula,data=train_data,method="class",control=rpart.control(maxdepth = input$tree_depth,minsplit = input$minisplit))
      
      #Predictions-----
      
      predictions<-predict(tree_model,newdata=test_data,type="class")
      
      #Confusion Matrix--------
      
      confusion<-table(Actual=test_data$Legendary,Predicted=predictions)
      
      
      #Return Model-----
      list( model=tree_model,train_data=train_data,test_data=test_data, predictions=predictions,confusion=confusion)
    })
  
  #Decision Tree Plot-------
  output$decision_tree<-renderPlot({
    req(model()) 
    rpart.plot(model()$model, type=4,extra=104,fallen.leaves=TRUE,main="Decision Tree for Predicting Legendary Pokémon")})
  
  #Tree Summary---------
  
  output$tree_summary<-renderPrint({
    req(model())
    print(model()$model)})
  
  #Confusion Matrix--------
    
  output$confusion_matrix<- renderTable({
    req(model())
    model()$confusion
  })
  
  #Accuracy-------
  
  output$accuracy<-renderText({
    req(model())
    cm<-model()$confusion
    accuracy<-sum(diag(cm))/sum(cm)
    
    paste0(round(accuracy*100,2),"%")
  })
  
  #Sensitivity-------
  
  output$sensitivity<-renderText({
    req(model())
    cm<-model()$confusion
    TP<-cm["Legendary","Legendary"]
    FN<-cm["Legendary","Non-Legendary"]
    
    sensitivity<-TP/(TP+FN)
    
    paste0(round(sensitivity*100,2),"%")

  })
  
  #Specificity------
  output$specificity<-renderText({
    req(model())
    cm<-model()$confusion
    TN<-cm["Non-Legendary","Non-Legendary"]
    FP<-cm["Non-Legendary","Legendary"]
    
    specificity<-TN/(TN+FP)
    
    paste0(round(specificity*100,2),"%")
  })
  
  #Performance Interpreted------
  output$performance_text<-renderText({
    req(model())
    cm<-model()$confusion
    accuracy<-sum(diag(cm))/sum(cm)
    
    paste(
      "The Decision Tree correctly classified",
      round(accuracy*100,2),
      "% of the Pokémon in the dataset.")
  })
  
}

# Run the application 
shinyApp(ui = ui, server = server)
