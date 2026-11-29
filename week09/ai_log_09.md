# Week 9 — AI log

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
 
| Assistant | Model    | Free or paid                   |    Plan               |
|ChatGPT    | GPT-6.2  |paid                            |   ChatGPT Plus        |
| Gemini    | Gemini   | free ( for students)           |    Google AI plus     |






## 2. Every use of an assistant this week

<!--
One row for each time an assistant really helped or was tried, in the order of the week. Write every real use,
not only the good ones.
"How I checked it": what you did before you kept the answer, for example: read all of the diff, ran the tests,
tried it on the phone, compared it with api.md, did not check.
"What I did with it": kept as it was / changed (what) / refused (why).
"Commit": the commit where the result went, or "not kept".
Example row:
| BUG-03, the empty bubble on 503 | ChatGPT | why the chat screen shows an empty bubble when the server answers 503 | read the diff; ran TC-012-04 again on the phone | kept the fix, refused the retry loop it added | e4f5a6b |

Haftanın sırasıyla, bir asistanın gerçekten yardım ettiği ya da denendiği her kullanım için bir satır. Yalnız
iyi gidenleri değil, her gerçek kullanımı yaz. "How I checked it": cevabı tutmadan önce ne yaptın (diff'in
tamamını okudum, testleri çalıştırdım, telefonda denedim, api.md ile karşılaştırdım, kontrol etmedim).
"What I did with it": olduğu gibi tuttum / değiştirdim (neyi) / reddettim (neden).
-->
| What for | Assistant | What I asked, in short | How I checked it | What I did with it | Commit |
|---|---|---|---|---|---|
| REQ-002 | ChatGPT | Add hourly weather forecasts | Checked the weather API and forecast in the app | Kept the changes | bcb3650 |
| REQ-002, REQ-003 | ChatGPT | Improve location search and outfit recommendations | Tested country and city search in the app | Kept the changes | f65b5cf |
| REQ-001 | ChatGPT | Fix verification emails on Render | Tested login using my email | Kept the solution | 087fe48 |
| REQ-004, REQ-005 | ChatGPT | Improve the avatar customization screen | Ran Flutter analyze and tested the screen | The layout still had problems and needed more changes | not kept |
| Week 9 checker | ChatGPT | Explain the failed checks and Git warnings | Ran the deliverables checker and checked Git history | Kept the advice and did not change old commits | not kept |

## 3. How I worked with assistants this week

This week, I used AI when I needed help fixing errors, improving my application, and understanding the checker requirements. I usually checked the answers by running tests, checking the terminal output, and testing the application. I kept the suggestions that worked and avoided changes that could cause problems with my existing backend. AI helped me improve the weather forecast and location search, but some suggestions for the avatar screen did not work as expected.

## 4. What I did without an assistant

I decided how I wanted the application to look and which features to keep or remove. I also tested the application myself and decided which AI suggestions were suitable for my project.

## 5. Next week

Next week, I will ask AI to make smaller changes and test each change before moving on to the next task.

## 6. Before this course and now

Before this course, I mainly used AI to help me write long sections of code, while I came up with the logic myself. Now, I discuss my ideas and logic with AI to see how they can be improved before implementing them. Instead of just using AI to generate code, I use it more as a tool to improve my problem-solving skills and explore different solutions. 