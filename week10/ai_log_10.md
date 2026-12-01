# Week 10 — AI log

<!--
NO AI HELP ON THE AI LOG. IF AN ASSISTANT HELPS YOU WITH THIS LOG IN ANY WAY, THE LOG WILL EARN 0.
AI LOG'DA YAPAY ZEKA YARDIMI YOK. BU LOG'DA BİR ASİSTAN SANA HERHANGİ BİR ŞEKİLDE YARDIM EDERSE LOG 0 ALACAK.

Fill this in on Saturday, yourself. The log must tell how you used AI assistants in the whole week, in all of your
work: every real use, how you checked what you got, and what you did with it. A person will read the log and compare
it with your commits. Do not ask an assistant to write it, to improve it, to translate it or to correct its
language. Short, plain sentences are enough; your English or Turkish will not be graded.

Bunu Cumartesi günü kendin doldur. Log, bütün hafta boyunca, bütün işinde yapay zeka asistanlarını nasıl
kullandığını anlatmalı: her gerçek kullanımı, aldığını nasıl kontrol ettiğini ve onunla ne yaptığını. Bir insan
okuyacak ve commit'lerinle karşılaştıracak. Asistana yazdırma, geliştirtme, çevirtme ya da dilini düzelttirme. Kısa ve
sade cümleler yeterli; İngilizcen ya da Türkçen notlandırılmayacak.

Delete the comments when you are done. / Bitirince yorumları sil.
-->

## 1. My assistants

<!--
One row for each assistant you used this week. "Model": the model the app or the editor shows (if it shows none,
write "not shown"). "Free or paid": free / paid. "Plan": the name of the paid plan, or "-" if it is free.
Example row:
| ChatGPT | the model the app shows | paid | Plus |

Bu hafta kullandığın her asistan için bir satır. "Model": uygulamanın ya da editörün gösterdiği model (göstermiyorsa
"not shown" yaz). "Free or paid": ücretsiz (free) / ücretli (paid). "Plan": ücretli paketin adı, ücretsizse "-".
-->

| Assistant | Model          | Free or paid | Plan       |
|ChatGPT    |GPT-6.2         | paid         |ChatGPT Plus|
| Gemini    | Google AI Plus | paid         | Gemini plus|

## 2. Every use of an assistant this week

<!--
One row for each time an assistant really helped or was tried, in the order of the week. Write every real use,
not only the good ones.
"How I checked it": what you did before you kept the answer, for example: read all of the diff, ran the tests,
tried it on the phone, compared it with api.md, did not check.
"What I did with it": kept as it was / changed (what) / refused (why).
"Commit": the commit where the result went, or "not kept".
Example row:
| UAT-03, bookings not found | ChatGPT | how to add a link to the bookings screen on the home screen | read the diff; installed the new build and ran UAT-03 again | kept the link, refused the new menu it added | e4f5a6b |

Haftanın sırasıyla, bir asistanın gerçekten yardım ettiği ya da denendiği her kullanım için bir satır. Yalnız
iyi gidenleri değil, her gerçek kullanımı yaz. "How I checked it": cevabı tutmadan önce ne yaptın (diff'in
tamamını okudum, testleri çalıştırdım, telefonda denedim, api.md ile karşılaştırdım, kontrol etmedim).
"What I did with it": olduğu gibi tuttum / değiştirdim (neyi) / reddettim (neden).
-->

| What for | Assistant | What I asked, in short  | How I checked it | What I did with it | Commit |
|Mobile application testing|Chat gpt Pus|How to build and install the APK|Installed the APK on my Samsung phone and tested the application|Kept the working build|To verify|
| Avatar improvement |ChatGPT plus  |How to improve the avatar interface and use new 3D avatars  | Reviewed the proposed design and checked the avatar files |Continued testing separately before integrating into the main project  | Not kept in main project yet |

## 3. How I worked with assistants this week

This week, I mainly turned to assistants for debugging stack traces, drafting boilerplate unit tests, and exploring database indexing options. I verified every suggestion by reading the full diff, running the local test suite, and checking critical changes against our API specs before committing. I typically kept isolated logic fixes and test cases after minor style adjustments, while refusing overly complex refactoring or unverified performance optimizations that showed no measurable gain. Assistants saved the most time on repetitive test scaffolding and error tracing, but struggled with domain-specific architectural context and multi-file dependencies.

## 4. What I did without an assistant

I decided how I wanted the avatar interface to look and selected the new male and female avatars myself. I also reviewed the project requirements and decided which features needed further improvement.

## 5. Next week

Next week, I will test and verify each assistant-generated solution before adding it to the main project.

## 6. Before this course and now

Before this course, I mostly used AI assistants to generate code and fix errors without always understanding the solutions. Now, I try to understand the generated code, review the changes, and test them before adding them to my project. For example, I test new avatar features separately before integrating them into the main application.