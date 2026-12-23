#lang at-exp racket

(require racket/format)
(require syntax/parse/define)
(require scribble/html)
(require "lib.rkt")

;; Publication data representations

(struct conf  (fullname short to-appear?))
(define/contract (mk-conference name short #:to-appear? [to-appear? #f])
  (->* (any/c string?)
       (#:to-appear? boolean?)
       conf?)
  (conf (format "~a (~a)" name short) short to-appear?))

(struct pub (key title conference slides? video-url url paper-url award note authors)
  #:constructor-name mk-publication)
(define/contract (mk-pub
                  key
                  #:title title
                  #:conference conference
                  #:slides? [slides? #f]
                  #:video-url [video-url null]
                  #:url [url null]
                  #:paper-url [paper-url #f]
                  #:award [award #f]
                  #:note [note #f]
                  #:authors authors)
  (->* (string?
        #:title any/c
        #:conference conf?
        #:authors (listof any/c))
       (#:slides? boolean?
        #:video-url (or/c string? null)
        #:url (or/c string? null)
        #:paper-url (or/c string? #f)
        #:award (or/c string? #f)
        #:note any/c)
       pub?)
  (mk-publication key title conference slides? video-url url paper-url award note authors))
(define (pub-published? pub)
  (not (conf-to-appear? (pub-conference pub))))

;; HTML formatting for publications

(define (html/conf conference)
  (-> conf? any/c)
  (let* ([short (conf-short conference)]
         [long (conf-fullname conference)]
         [abbrv-conf (if (equal? long "")
                       @short
                       (@abbr[title: long]{@short})
                       )])
    @span[class: "pub-conference"]{
 (@(if (conf-to-appear? conference)
       @list{conditionally accepted to @abbrv-conf}
       abbrv-conf))
 }))

(define/contract (html/pub-title pub)
  (-> pub? any/c)
  (let ([key (pub-key pub)]
        [title (pub-title pub)]
        [url (pub-url pub)])
    @div{
 @span[class: "pub-title"]{
  @(cond
     [url (a 'href: url title)]
     [(pub-published? pub) (file-link @~a{papers/@|key|.pdf} title)]
     [else title])
 }
 @nbsp
 @html/conf[(pub-conference pub)]
 }))

(define-simple-macro (ifdef cond:expr body:expr ...)
  (if cond (list body ...) ""))

(define/contract (html/pub-links pub)
  (-> pub? any/c)
  (let ([key (pub-key pub)]
        [url (pub-url pub)]
        [paper-url (pub-paper-url pub)])
    @ifdef[(or paper-url url (pub-published? pub))]{
 @div[class: "pub-links"]{
  @a[href: (or paper-url url @~a{papers/@|key|.pdf})]{
   @img[title: "Paper" 'alt: "paper icon"
        src: "assets/file.svg" 'height: 16 'width: 16]
  }
  @ifdef[(pub-slides? pub)]{
   @file-link[@~a{papers/@|key|-slides.pdf}]{
    @img[title: "Slides" 'alt: "slides icon"
         src: "assets/slides.svg" 'height: 16 'width: 16]
  }}
  }}))

(define/contract (html/authors pub)
  (-> pub? any/c)
  (add-between (pub-authors pub) ", " #:before-last ", and "))

(define/contract (html/pub pub)
  (-> pub? any/c)
  @div[class: "pub"]{
 @div[class: "pub-header container"]{
  @html/pub-title[pub]
  @html/pub-links[pub]
 }
 @html/authors[pub]
 @(let ([award (pub-award pub)])
    (if award @div[class: "pub-award"]{@award} ""))
 @(let ([note (pub-note pub)])
    (if note @div[class: "pub-note"]{@note} ""))
 })

;; The publication list

(provide pubs)
(define (pubs)
  (let* ([chris* @span[class: "self-author"]{Linrong Cai*}]
         [chris @span[class: "self-author"]{Linrong Cai}]
         [dagger (entity 'dagger)]
         [chris-core @span[class: "self-author"]{Linrong Cai@dagger}]

         [pub-list
          (list
            (mk-pub "xstack:iclr2027"
                    #:title "XStack: A Benchmark for ML Repo Migration"
                    #:conference (mk-conference
                                  "International Conference on Learning Representations"
                                  "ICLR 2027")
                    #:url "https://zlab-princeton.github.io/XStack/"
                    #:paper-url "https://arxiv.org/pdf/2611.08472"
                    #:authors (list chris "Taiming Lu" "Haozhe Chen" "Zhuang Liu"))
            (mk-pub "vero:eccv2026"
                    #:title "Vero: An Open RL Recipe for General Visual Reasoning"
                    #:conference (mk-conference
                                  "European Conference on Computer Vision"
                                  "ECCV 2026, CVPR 2026 DataMFM Oral, ECCV 2026 UniWorld Oral")
                    #:url "https://vero-reasoning.github.io/"
                    #:paper-url "https://arxiv.org/pdf/2604.04917"
                    #:authors (list "Gabriel Sarch*" chris* "Qunzhong Wang" "Haoyang Wu" "Danqi Chen" "Zhuang Liu"))
            (mk-pub "boxwrench:neurips2024"
                    #:title "Stronger Than You Think: Benchmarking Weak Supervision on Realistic Tasks"
                    #:conference (mk-conference
                                  "Conference on Neural Information Processing Systems, Datasets and Benchmarks Track"
                                  "NeurIPS 2024 D&B")
                    #:url "pages/boxwrench.html"
                    #:authors (list chris* "Tianyi Zhang*" "Nicholas Roberts" "Jeffrey Li" "Neel Guha" "Frederic Sala"))
            (mk-pub "zero-shot-robust:iclr2024"
                    #:title "Zero-Shot Robustification of Zero-Shot Models"
                    #:conference (mk-conference
                                  "International Conference on Learning Representations"
                                  "ICLR 2024, NeurIPS 2023 R0-FoMo Oral")
                    #:url "https://arxiv.org/pdf/2309.04344"
                    #:award "Best Paper Honorable Mention"
                    #:authors (list "Dyah Adila*" "Changho Shin*" chris "Frederic Sala"))
            (mk-pub "persist:arxiv2026"
                    #:title "Learning to Persist in Visual Search"
                    #:conference (mk-conference "arXiv preprint" "arXiv 2026")
                    #:url "https://arxiv.org/abs/2611.36436"
                    #:paper-url "https://arxiv.org/pdf/2611.36436"
                    #:note (list "* project lead, " dagger " core contributor")
                    #:authors (list (list "Gabriel Sarch*" dagger) (list "Haoyang Wu" dagger) (list "Yipeng Zhang" dagger)
                                    chris-core "Katerina Fragkiadaki" "Danqi Chen" "Zhuang Liu"))
            (mk-pub "imagegen-reasoning:arxiv2026"
                    #:title "Can image generation help visual reasoning? An empirical study"
                    #:conference (mk-conference "arXiv preprint" "arXiv 2026")
                    #:url "https://arxiv.org/abs/2611.34935"
                    #:paper-url "https://arxiv.org/pdf/2611.34935"
                    #:note "Mentored undergraduate students on this project."
                    #:authors (list "Xueyang Yu" "Yifan Jing" "Taiming Lu" chris "Zhipeng Cai" "Yunyang Xiong" "Gabriel Sarch" "Zhuang Liu"))
            (mk-pub "occludebench:arxiv2026"
                    #:title "OccludeBench: Can VLMs Find What's Missing?"
                    #:conference (mk-conference "arXiv preprint" "arXiv 2026, CVPR 2026 ViSCALE")
                    #:url "https://arxiv.org/abs/2610.13790"
                    #:paper-url "https://arxiv.org/pdf/2610.13790"
                    #:note "Mentored three Princeton undergraduates on this project."
                    #:authors (list "Jasin Cekinmez" "Addison J. Wu" "Ryo Mitsuhashi" chris "Xingyu Fu" "Zhuang Liu"))
           )])
    (map html/pub pub-list)))
